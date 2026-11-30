/*****************************************************************************
 * Copyright (C) 2026 VLC authors and VideoLAN
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * ( at your option ) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston MA 02110-1301, USA.
 *****************************************************************************/

#include "player/player_inspector_controller.hpp"

#include "player/player_controller.hpp"
#include "player/input_models.hpp"
#include "playlist/playlist_controller.hpp"

#include <vlc_configuration.h>
#include <vlc_variables.h>
#include <vlc_cxx_helpers.hpp>

#include <QCollator>
#include <QCryptographicHash>
#include <QDesktopServices>
#include <QDir>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QSettings>
#include <QUuid>
#include <QtMath>

#include <algorithm>
#include <iterator>
#include <utility>

namespace {

struct EqPresetDef {
    const char* name;
    double preamp;
    double bands[10];
};

constexpr EqPresetDef kEqPresets[] = {
    { "Flat",       0.0, {  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0,  0.0 } },
    { "Rock",       5.0, {  4.8,  3.2, -3.2, -4.8, -2.0,  2.4,  5.2,  6.4,  6.4,  6.4 } },
    { "Pop",        3.5, { -1.2,  2.8,  4.4,  4.8,  3.2, -0.8, -1.6, -1.6, -1.2, -1.2 } },
    { "Classical",  0.0, {  0.0,  0.0,  0.0,  0.0,  0.0,  0.0, -4.4, -4.4, -4.4, -5.6 } },
    { "Vocal",      2.0, { -3.0, -2.0, -0.5,  2.5,  5.0,  5.5,  4.0,  1.5, -1.0, -2.0 } },
    { "Bass Boost", 4.0, {  7.5,  6.0,  4.5,  2.5,  0.5, -1.0, -1.5, -1.0,  0.0,  0.0 } },
};

struct VideoPresetDef {
    const char* name;
    double brightness;
    double contrast;
    double saturation;
    double hue;
    double gamma;
};

constexpr VideoPresetDef kVideoPresets[] = {
    { "Default", 1.00, 1.00, 1.00,  0.0, 1.00 },
    { "Cinema",  0.96, 1.08, 0.94,  0.0, 1.08 },
    { "Vivid",   1.04, 1.12, 1.32,  0.0, 0.98 },
    { "Warm",    1.02, 1.04, 1.08, 12.0, 1.04 },
    { "Night",   0.88, 1.10, 0.85,  0.0, 1.22 },
};

QString readConfigString(const char* name)
{
    if (!config_FindConfig(name))
        return QString();
    auto raw = vlc::wrap_cptr(config_GetPsz(name));
    return raw ? QString::fromUtf8(raw.get()) : QString();
}

int64_t readConfigInt(const char* name, int64_t fallback = 0)
{
    if (!config_FindConfig(name))
        return fallback;
    return config_GetInt(name);
}

float readConfigFloat(const char* name, float fallback = 0.0f)
{
    if (!config_FindConfig(name))
        return fallback;
    return config_GetFloat(name);
}

void writeConfigString(const char* name, const QString& value)
{
    if (config_FindConfig(name))
        config_PutPsz(name, value.toUtf8().constData());
}

void writeConfigInt(const char* name, int64_t value)
{
    if (config_FindConfig(name))
        config_PutInt(name, value);
}

void writeConfigFloat(const char* name, float value)
{
    if (config_FindConfig(name))
        config_PutFloat(name, value);
}

bool filterContains(const QString& chain, const QString& filterName)
{
    const QStringList parts = chain.split(QLatin1Char(':'), Qt::SkipEmptyParts);
    for (const QString& part : parts)
    {
        if (part.compare(filterName, Qt::CaseInsensitive) == 0)
            return true;
    }
    return false;
}

} // namespace

PlayerInspectorController::PlayerInspectorController(qt_intf_t *p_intf, QObject *parent)
    : QObject(parent)
    , m_intf(p_intf)
{
    for (int i = 0; i < 10; ++i)
        m_equalizerBands.append(0.0);

    loadFromConfig();
    loadShowPresets();

    m_sleepTimer.setInterval(1000);
    connect(&m_sleepTimer, &QTimer::timeout, this, [this]() {
        if (m_sleepTimerRemainingSec <= 1)
        {
            m_sleepTimer.stop();
            m_sleepTimerMinutes = 0;
            m_sleepTimerRemainingSec = 0;
            emit sleepTimerChanged();
            if (m_intf && m_intf->p_mainPlaylistController)
                m_intf->p_mainPlaylistController->pause();
            return;
        }
        --m_sleepTimerRemainingSec;
        emit sleepTimerChanged();
    });
}

void PlayerInspectorController::loadFromConfig()
{
    m_subtitleFont = readConfigString("freetype-font");
    m_subtitleRelSize = static_cast<int>(readConfigInt("freetype-rel-fontsize", 16));
    m_subtitleExactSize = static_cast<int>(readConfigInt("freetype-fontsize", 0));
    m_subtitleOutline = static_cast<int>(readConfigInt("freetype-outline-thickness", 4));
    m_subtitlePreferredLanguage = readConfigString("sub-language");

    if (m_intf && m_intf->mainSettings)
        m_subtitleUseExactSize = m_intf->mainSettings->value(QStringLiteral("Redesign/sub-use-exact-size"), false).toBool();

    const QString aFilter = readConfigString("audio-filter");
    m_equalizerEnabled = filterContains(aFilter, QStringLiteral("equalizer"));
    m_equalizerPreamp = qBound(-20.0, static_cast<double>(readConfigFloat("equalizer-preamp", 0.0f)), 20.0);
    const QString bandsStr = readConfigString("equalizer-bands");
    const QStringList bandParts = bandsStr.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    for (int i = 0; i < 10 && i < bandParts.size(); ++i)
    {
        bool ok = false;
        const double v = QLocale::c().toDouble(bandParts.at(i), &ok);
        if (ok)
            m_equalizerBands[i] = qBound(-20.0, v, 20.0);
    }

    const QString vFilter = readConfigString("video-filter");
    m_videoAdjustEnabled = filterContains(vFilter, QStringLiteral("adjust"));
    m_brightness = qBound(0.0, static_cast<double>(readConfigFloat("brightness", 1.0f)), 2.0);
    m_contrast = qBound(0.0, static_cast<double>(readConfigFloat("contrast", 1.0f)), 2.0);
    m_saturation = qBound(0.0, static_cast<double>(readConfigFloat("saturation", 1.0f)), 3.0);
    m_hue = qBound(-180.0, static_cast<double>(readConfigFloat("hue", 0.0f)), 180.0);
    m_gamma = qBound(0.01, static_cast<double>(readConfigFloat("gamma", 1.0f)), 10.0);
    if (filterContains(vFilter, QStringLiteral("transform")))
        m_transformType = readConfigString("transform-type");
}

void PlayerInspectorController::loadShowPresets()
{
    m_showPresets.clear();
    if (!m_intf || !m_intf->mainSettings)
        return;

    const QByteArray raw = m_intf->mainSettings->value(QStringLiteral("Redesign/ShowPresetsJson")).toByteArray();
    if (raw.isEmpty())
        return;

    const QJsonDocument doc = QJsonDocument::fromJson(raw);
    if (!doc.isArray())
        return;

    const QJsonArray arr = doc.array();
    for (const QJsonValue& val : arr)
    {
        if (val.isObject())
            m_showPresets.append(val.toObject().toVariantMap());
    }
}

void PlayerInspectorController::saveShowPresets()
{
    if (!m_intf || !m_intf->mainSettings)
        return;

    QJsonArray arr;
    for (const QVariant& item : m_showPresets)
        arr.append(QJsonObject::fromVariantMap(item.toMap()));

    m_intf->mainSettings->setValue(
        QStringLiteral("Redesign/ShowPresetsJson"),
        QJsonDocument(arr).toJson(QJsonDocument::Compact));
}

QStringList PlayerInspectorController::equalizerPresetNames() const
{
    QStringList names;
    names.reserve(static_cast<qsizetype>(std::size(kEqPresets)));
    for (const auto& preset : kEqPresets)
        names.append(QString::fromLatin1(preset.name));
    return names;
}

QStringList PlayerInspectorController::videoPresetNames() const
{
    QStringList names;
    names.reserve(static_cast<qsizetype>(std::size(kVideoPresets)));
    for (const auto& preset : kVideoPresets)
        names.append(QString::fromLatin1(preset.name));
    return names;
}

QString PlayerInspectorController::updateFilterChain(const QString& chain, const QString& filterName, bool enabled)
{
    QStringList list = chain.split(QLatin1Char(':'), Qt::SkipEmptyParts);
    list.erase(std::remove_if(list.begin(), list.end(), [&](const QString& entry) {
        return entry.compare(filterName, Qt::CaseInsensitive) == 0;
    }), list.end());
    if (enabled)
        list.append(filterName);
    return list.join(QLatin1Char(':'));
}

void PlayerInspectorController::setSubtitleFont(const QString& font)
{
    if (m_subtitleFont == font)
        return;
    m_subtitleFont = font;
    writeConfigString("freetype-font", font);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::setSubtitleRelSize(int relSize)
{
    if (m_subtitleRelSize == relSize)
        return;
    m_subtitleRelSize = relSize;
    writeConfigInt("freetype-rel-fontsize", relSize);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::setSubtitleExactSize(int px)
{
    const int clamped = qBound(0, px, 256);
    if (m_subtitleExactSize == clamped)
        return;
    m_subtitleExactSize = clamped;
    if (m_subtitleUseExactSize)
        writeConfigInt("freetype-fontsize", clamped);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::setSubtitleUseExactSize(bool useExact)
{
    if (m_subtitleUseExactSize == useExact)
        return;
    m_subtitleUseExactSize = useExact;
    if (m_intf && m_intf->mainSettings)
        m_intf->mainSettings->setValue(QStringLiteral("Redesign/sub-use-exact-size"), useExact);
    writeConfigInt("freetype-fontsize", useExact ? (m_subtitleExactSize > 0 ? m_subtitleExactSize : 28) : 0);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::setSubtitleOutline(int thickness)
{
    if (m_subtitleOutline == thickness)
        return;
    m_subtitleOutline = thickness;
    writeConfigInt("freetype-outline-thickness", thickness);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::setSubtitlePreferredLanguage(const QString& lang)
{
    if (m_subtitlePreferredLanguage == lang)
        return;
    m_subtitlePreferredLanguage = lang;
    writeConfigString("sub-language", lang);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit subtitleStyleChanged();
}

void PlayerInspectorController::saveShowPreset(const QString& name)
{
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty())
        return;

    QVariantMap entry;
    entry.insert(QStringLiteral("name"), trimmed);
    entry.insert(QStringLiteral("font"), m_subtitleFont);
    entry.insert(QStringLiteral("relSize"), m_subtitleRelSize);
    entry.insert(QStringLiteral("exactSize"), m_subtitleExactSize);
    entry.insert(QStringLiteral("useExactSize"), m_subtitleUseExactSize);
    entry.insert(QStringLiteral("outline"), m_subtitleOutline);
    entry.insert(QStringLiteral("eqPreset"), m_equalizerPreset);
    entry.insert(QStringLiteral("videoPreset"), m_videoPreset);
    if (m_intf && m_intf->p_mainPlayerController)
    {
        entry.insert(QStringLiteral("subDelayMs"), m_intf->p_mainPlayerController->getSubtitleDelayMS());
        entry.insert(QStringLiteral("audioDelayMs"), m_intf->p_mainPlayerController->getAudioDelayMS());
    }

    for (int i = 0; i < m_showPresets.size(); ++i)
    {
        if (m_showPresets.at(i).toMap().value(QStringLiteral("name")).toString()
            .compare(trimmed, Qt::CaseInsensitive) == 0)
        {
            m_showPresets[i] = entry;
            saveShowPresets();
            emit showPresetsChanged();
            return;
        }
    }

    m_showPresets.append(entry);
    saveShowPresets();
    emit showPresetsChanged();
}

void PlayerInspectorController::applyShowPreset(const QString& name)
{
    for (const QVariant& item : std::as_const(m_showPresets))
    {
        const QVariantMap map = item.toMap();
        if (map.value(QStringLiteral("name")).toString().compare(name, Qt::CaseInsensitive) != 0)
            continue;

        if (map.contains(QStringLiteral("font")))
            setSubtitleFont(map.value(QStringLiteral("font")).toString());
        if (map.contains(QStringLiteral("relSize")))
            setSubtitleRelSize(map.value(QStringLiteral("relSize")).toInt());
        if (map.contains(QStringLiteral("exactSize")))
            setSubtitleExactSize(map.value(QStringLiteral("exactSize")).toInt());
        if (map.contains(QStringLiteral("useExactSize")))
            setSubtitleUseExactSize(map.value(QStringLiteral("useExactSize")).toBool());
        if (map.contains(QStringLiteral("outline")))
            setSubtitleOutline(map.value(QStringLiteral("outline")).toInt());
        if (m_intf && m_intf->p_mainPlayerController)
        {
            if (map.contains(QStringLiteral("subDelayMs")))
                m_intf->p_mainPlayerController->setSubtitleDelayMS(map.value(QStringLiteral("subDelayMs")).toInt());
            if (map.contains(QStringLiteral("audioDelayMs")))
                m_intf->p_mainPlayerController->setAudioDelayMS(map.value(QStringLiteral("audioDelayMs")).toInt());
        }
        const QString eq = map.value(QStringLiteral("eqPreset")).toString();
        if (!eq.isEmpty() && eq != QStringLiteral("Custom"))
            applyEqualizerPreset(eq);
        const QString vid = map.value(QStringLiteral("videoPreset")).toString();
        if (!vid.isEmpty() && vid != QStringLiteral("Custom"))
            applyVideoPreset(vid);
        return;
    }
}

void PlayerInspectorController::deleteShowPreset(const QString& name)
{
    for (int i = 0; i < m_showPresets.size(); ++i)
    {
        if (m_showPresets.at(i).toMap().value(QStringLiteral("name")).toString()
            .compare(name, Qt::CaseInsensitive) == 0)
        {
            m_showPresets.removeAt(i);
            saveShowPresets();
            emit showPresetsChanged();
            return;
        }
    }
}

void PlayerInspectorController::applyEqualizerState(bool saveConfig)
{
    QStringList parts;
    parts.reserve(10);
    for (int i = 0; i < 10; ++i)
    {
        const double db = i < m_equalizerBands.size() ? m_equalizerBands.at(i).toDouble() : 0.0;
        parts.append(QLocale::c().toString(db, 'f', 1));
    }
    const QString bandsJoined = parts.join(QLatin1Char(' '));
    const QByteArray bandsUtf8 = bandsJoined.toUtf8();

    const QString cfgChain = readConfigString("audio-filter");
    const QString nextCfgChain = updateFilterChain(cfgChain, QStringLiteral("equalizer"), m_equalizerEnabled);

    writeConfigFloat("equalizer-preamp", static_cast<float>(m_equalizerPreamp));
    writeConfigString("equalizer-bands", bandsJoined);
    writeConfigString("audio-filter", nextCfgChain);

    if (m_intf && m_intf->p_mainPlayerController)
    {
        if (SharedAOut aout = m_intf->p_mainPlayerController->getAout())
        {
            QString liveChain;
            if (auto raw = vlc::wrap_cptr(var_GetNonEmptyString(aout.get(), "audio-filter")))
                liveChain = QString::fromUtf8(raw.get());
            else
                liveChain = cfgChain;
            const QString updatedLive = updateFilterChain(liveChain, QStringLiteral("equalizer"), m_equalizerEnabled);
            var_SetString(aout.get(), "audio-filter", updatedLive.toUtf8().constData());
            if (var_Type(aout.get(), "equalizer-preamp") != 0)
                var_SetFloat(aout.get(), "equalizer-preamp", static_cast<float>(m_equalizerPreamp));
            if (var_Type(aout.get(), "equalizer-bands") != 0)
                var_SetString(aout.get(), "equalizer-bands", bandsUtf8.constData());
        }
    }

    if (saveConfig && m_intf)
        config_SaveConfigFile(m_intf);
}

void PlayerInspectorController::setEqualizerEnabled(bool enabled)
{
    if (m_equalizerEnabled == enabled)
        return;
    m_equalizerEnabled = enabled;
    applyEqualizerState(true);
    emit equalizerChanged();
}

void PlayerInspectorController::setEqualizerPreamp(double preampDb)
{
    const double clamped = qBound(-20.0, preampDb, 20.0);
    if (qFuzzyCompare(m_equalizerPreamp + 100.0, clamped + 100.0))
        return;
    m_equalizerPreamp = clamped;
    m_equalizerPreset = QStringLiteral("Custom");
    applyEqualizerState(true);
    emit equalizerChanged();
}

void PlayerInspectorController::setEqualizerBand(int index, double db)
{
    if (index < 0 || index >= 10)
        return;
    const double clamped = qBound(-20.0, db, 20.0);
    if (qFuzzyCompare(m_equalizerBands.at(index).toDouble() + 100.0, clamped + 100.0))
        return;
    m_equalizerBands[index] = clamped;
    m_equalizerEnabled = true;
    m_equalizerPreset = QStringLiteral("Custom");
    applyEqualizerState(true);
    emit equalizerChanged();
}

void PlayerInspectorController::applyEqualizerPreset(const QString& name)
{
    for (const auto& preset : kEqPresets)
    {
        if (QString::fromLatin1(preset.name).compare(name, Qt::CaseInsensitive) == 0)
        {
            m_equalizerPreset = QString::fromLatin1(preset.name);
            m_equalizerPreamp = preset.preamp;
            for (int i = 0; i < 10; ++i)
                m_equalizerBands[i] = preset.bands[i];
            m_equalizerEnabled = (m_equalizerPreset != QStringLiteral("Flat"));
            applyEqualizerState(true);
            emit equalizerChanged();
            return;
        }
    }
}

void PlayerInspectorController::resetAudio()
{
    applyEqualizerPreset(QStringLiteral("Flat"));
    if (m_intf && m_intf->p_mainPlayerController)
        m_intf->p_mainPlayerController->setAudioDelayMS(0);
}

void PlayerInspectorController::applyVideoState(bool saveConfig)
{
    QString nextCfgChain = readConfigString("video-filter");
    nextCfgChain = updateFilterChain(nextCfgChain, QStringLiteral("adjust"), m_videoAdjustEnabled);
    nextCfgChain = updateFilterChain(nextCfgChain, QStringLiteral("transform"), !m_transformType.isEmpty());

    writeConfigString("video-filter", nextCfgChain);
    writeConfigFloat("brightness", static_cast<float>(m_brightness));
    writeConfigFloat("contrast", static_cast<float>(m_contrast));
    writeConfigFloat("saturation", static_cast<float>(m_saturation));
    writeConfigFloat("hue", static_cast<float>(m_hue));
    writeConfigFloat("gamma", static_cast<float>(m_gamma));
    if (!m_transformType.isEmpty())
        writeConfigString("transform-type", m_transformType);

    if (m_intf && m_intf->p_mainPlayerController)
    {
        if (SharedVOutThread vout = m_intf->p_mainPlayerController->getVout())
        {
            QString liveChain;
            if (auto raw = vlc::wrap_cptr(var_GetString(vout.get(), "video-filter")))
                liveChain = QString::fromUtf8(raw.get());
            else
                liveChain = nextCfgChain;

            liveChain = updateFilterChain(liveChain, QStringLiteral("adjust"), m_videoAdjustEnabled);
            liveChain = updateFilterChain(liveChain, QStringLiteral("transform"), !m_transformType.isEmpty());
            var_SetString(vout.get(), "video-filter", liveChain.toUtf8().constData());

            if (var_Type(vout.get(), "brightness") != 0)
                var_SetFloat(vout.get(), "brightness", static_cast<float>(m_brightness));
            if (var_Type(vout.get(), "contrast") != 0)
                var_SetFloat(vout.get(), "contrast", static_cast<float>(m_contrast));
            if (var_Type(vout.get(), "saturation") != 0)
                var_SetFloat(vout.get(), "saturation", static_cast<float>(m_saturation));
            if (var_Type(vout.get(), "hue") != 0)
                var_SetFloat(vout.get(), "hue", static_cast<float>(m_hue));
            if (var_Type(vout.get(), "gamma") != 0)
                var_SetFloat(vout.get(), "gamma", static_cast<float>(m_gamma));
            if (!m_transformType.isEmpty() && var_Type(vout.get(), "transform-type") != 0)
                var_SetString(vout.get(), "transform-type", m_transformType.toUtf8().constData());
        }
    }

    if (saveConfig && m_intf)
        config_SaveConfigFile(m_intf);
}

void PlayerInspectorController::setVideoAdjustEnabled(bool enabled)
{
    if (m_videoAdjustEnabled == enabled)
        return;
    m_videoAdjustEnabled = enabled;
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setBrightness(double val)
{
    const double clamped = qBound(0.0, val, 2.0);
    m_brightness = clamped;
    m_videoAdjustEnabled = true;
    m_videoPreset = QStringLiteral("Custom");
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setContrast(double val)
{
    const double clamped = qBound(0.0, val, 2.0);
    m_contrast = clamped;
    m_videoAdjustEnabled = true;
    m_videoPreset = QStringLiteral("Custom");
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setSaturation(double val)
{
    const double clamped = qBound(0.0, val, 3.0);
    m_saturation = clamped;
    m_videoAdjustEnabled = true;
    m_videoPreset = QStringLiteral("Custom");
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setHue(double val)
{
    const double clamped = qBound(-180.0, val, 180.0);
    m_hue = clamped;
    m_videoAdjustEnabled = true;
    m_videoPreset = QStringLiteral("Custom");
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setGamma(double val)
{
    const double clamped = qBound(0.01, val, 10.0);
    m_gamma = clamped;
    m_videoAdjustEnabled = true;
    m_videoPreset = QStringLiteral("Custom");
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::setTransformType(const QString& transform)
{
    if (m_transformType == transform)
        return;
    m_transformType = transform;
    applyVideoState(true);
    emit videoAdjustChanged();
}

void PlayerInspectorController::applyVideoPreset(const QString& name)
{
    for (const auto& preset : kVideoPresets)
    {
        if (QString::fromLatin1(preset.name).compare(name, Qt::CaseInsensitive) == 0)
        {
            m_videoPreset = QString::fromLatin1(preset.name);
            m_brightness = preset.brightness;
            m_contrast = preset.contrast;
            m_saturation = preset.saturation;
            m_hue = preset.hue;
            m_gamma = preset.gamma;
            m_videoAdjustEnabled = (m_videoPreset != QStringLiteral("Default"));
            applyVideoState(true);
            emit videoAdjustChanged();
            return;
        }
    }
}

void PlayerInspectorController::resetVideo()
{
    m_transformType.clear();
    applyVideoPreset(QStringLiteral("Default"));
}

void PlayerInspectorController::setSleepTimer(int minutes)
{
    if (minutes <= 0)
    {
        m_sleepTimer.stop();
        m_sleepTimerMinutes = 0;
        m_sleepTimerRemainingSec = 0;
        emit sleepTimerChanged();
        return;
    }
    m_sleepTimerMinutes = minutes;
    m_sleepTimerRemainingSec = minutes * 60;
    m_sleepTimer.start();
    emit sleepTimerChanged();
}

void PlayerInspectorController::seekToMs(qint64 timeMs)
{
    if (m_intf && m_intf->p_mainPlayerController)
        m_intf->p_mainPlayerController->setTime(VLCTime(VLCDuration::fromMS(timeMs)));
}

QString PlayerInspectorController::bookmarkSettingsKey(const QUrl& url)
{
    const QByteArray digest = QCryptographicHash::hash(
        url.toString().toUtf8(), QCryptographicHash::Sha1).toHex().left(16);
    return QStringLiteral("Redesign/Bookmarks/%1").arg(QString::fromLatin1(digest));
}

void PlayerInspectorController::refreshBookmarksForUrl(const QUrl& url)
{
    m_bookmarks.clear();
    if (!url.isValid() || url.isEmpty() || !m_intf || !m_intf->mainSettings)
    {
        emit bookmarksChanged();
        return;
    }

    const QByteArray raw = m_intf->mainSettings->value(bookmarkSettingsKey(url)).toByteArray();
    const QJsonDocument doc = QJsonDocument::fromJson(raw);
    if (doc.isArray())
    {
        const QJsonArray arr = doc.array();
        for (const QJsonValue& val : arr)
        {
            if (val.isObject())
                m_bookmarks.append(val.toObject().toVariantMap());
        }
    }
    emit bookmarksChanged();
}

void PlayerInspectorController::addQuickBookmark(const QUrl& url, const QString& label)
{
    if (!url.isValid() || url.isEmpty() || !m_intf || !m_intf->mainSettings || !m_intf->p_mainPlayerController)
        return;

    const VLCTime now = m_intf->p_mainPlayerController->getTime();
    const qint64 timeMs = now.valid() ? static_cast<qint64>(MS_FROM_VLC_TICK(now.toVLCTick())) : 0;
    const QString timeText = now.valid() ? now.formatHMS() : QStringLiteral("00:00:00");
    const QString finalLabel = label.trimmed().isEmpty()
        ? QStringLiteral("Bookmark at %1").arg(timeText)
        : label.trimmed();

    QVariantMap item;
    item.insert(QStringLiteral("id"), QUuid::createUuid().toString(QUuid::WithoutBraces));
    item.insert(QStringLiteral("label"), finalLabel);
    item.insert(QStringLiteral("timeMs"), timeMs);
    item.insert(QStringLiteral("timeText"), timeText);

    m_bookmarks.append(item);
    std::sort(m_bookmarks.begin(), m_bookmarks.end(), [](const QVariant& a, const QVariant& b) {
        return a.toMap().value(QStringLiteral("timeMs")).toLongLong()
             < b.toMap().value(QStringLiteral("timeMs")).toLongLong();
    });

    QJsonArray arr;
    for (const QVariant& entry : std::as_const(m_bookmarks))
        arr.append(QJsonObject::fromVariantMap(entry.toMap()));
    m_intf->mainSettings->setValue(
        bookmarkSettingsKey(url),
        QJsonDocument(arr).toJson(QJsonDocument::Compact));

    emit bookmarksChanged();
}

void PlayerInspectorController::removeQuickBookmark(const QUrl& url, const QString& id)
{
    if (!url.isValid() || url.isEmpty() || !m_intf || !m_intf->mainSettings)
        return;

    for (int i = 0; i < m_bookmarks.size(); ++i)
    {
        if (m_bookmarks.at(i).toMap().value(QStringLiteral("id")).toString() == id)
        {
            m_bookmarks.removeAt(i);
            QJsonArray arr;
            for (const QVariant& entry : std::as_const(m_bookmarks))
                arr.append(QJsonObject::fromVariantMap(entry.toMap()));
            m_intf->mainSettings->setValue(
                bookmarkSettingsKey(url),
                QJsonDocument(arr).toJson(QJsonDocument::Compact));
            emit bookmarksChanged();
            return;
        }
    }
}

void PlayerInspectorController::refreshSiblingFiles(const QUrl& currentUrl)
{
    m_siblingFiles.clear();
    if (!currentUrl.isLocalFile())
    {
        emit siblingFilesChanged();
        return;
    }

    const QFileInfo currentInfo(currentUrl.toLocalFile());
    const QDir dir = currentInfo.dir();
    if (!dir.exists())
    {
        emit siblingFilesChanged();
        return;
    }

    const QStringList filters = {
        QStringLiteral("*.mp4"), QStringLiteral("*.mkv"), QStringLiteral("*.mov"),
        QStringLiteral("*.avi"), QStringLiteral("*.webm"), QStringLiteral("*.m4v"),
        QStringLiteral("*.flv"), QStringLiteral("*.wmv"), QStringLiteral("*.ts"),
        QStringLiteral("*.m2ts"), QStringLiteral("*.mp3"), QStringLiteral("*.flac"),
        QStringLiteral("*.wav"), QStringLiteral("*.ogg"), QStringLiteral("*.opus"),
        QStringLiteral("*.m4a"), QStringLiteral("*.aac")
    };

    QFileInfoList entries = dir.entryInfoList(filters, QDir::Files | QDir::Readable, QDir::NoSort);
    QCollator collator;
    collator.setNumericMode(true);
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(entries.begin(), entries.end(), [&](const QFileInfo& a, const QFileInfo& b) {
        return collator.compare(a.fileName(), b.fileName()) < 0;
    });

    const qsizetype limit = qMin<qsizetype>(entries.size(), 200);
    const QLocale locale;
    for (qsizetype i = 0; i < limit; ++i)
    {
        const QFileInfo& fi = entries.at(i);
        QVariantMap map;
        map.insert(QStringLiteral("name"), fi.fileName());
        map.insert(QStringLiteral("url"), QUrl::fromLocalFile(fi.absoluteFilePath()));
        map.insert(QStringLiteral("isCurrent"), fi.absoluteFilePath() == currentInfo.absoluteFilePath());
        map.insert(QStringLiteral("sizeText"), locale.formattedDataSize(fi.size()));
        m_siblingFiles.append(map);
    }

    emit siblingFilesChanged();
}

void PlayerInspectorController::openContainingFolder(const QUrl& currentUrl)
{
    if (!currentUrl.isLocalFile())
        return;
    const QFileInfo fi(currentUrl.toLocalFile());
    if (fi.dir().exists())
        QDesktopServices::openUrl(QUrl::fromLocalFile(fi.absolutePath()));
}

QVariantMap PlayerInspectorController::mediaTechnicalInfo() const
{
    QVariantMap info;
    if (!m_intf || !m_intf->p_mainPlayerController)
        return info;

    PlayerController* pc = m_intf->p_mainPlayerController;
    const QUrl url = pc->getUrl();
    info.insert(QStringLiteral("title"), pc->getTitle().isEmpty() ? pc->getName() : pc->getTitle());
    info.insert(QStringLiteral("source"), url.isLocalFile() ? url.toLocalFile() : url.toString());
    info.insert(QStringLiteral("speed"), QStringLiteral("%1x").arg(pc->getRate(), 0, 'f', 2));
    info.insert(QStringLiteral("videoTracks"), pc->getVideoTracks() ? pc->getVideoTracks()->rowCount() : 0);
    info.insert(QStringLiteral("audioTracks"), pc->getAudioTracks() ? pc->getAudioTracks()->rowCount() : 0);
    info.insert(QStringLiteral("subtitleTracks"), pc->getSubtitleTracks() ? pc->getSubtitleTracks()->rowCount() : 0);

    if (url.isLocalFile())
    {
        const QFileInfo fi(url.toLocalFile());
        info.insert(QStringLiteral("container"), fi.suffix().toUpper());
        info.insert(QStringLiteral("sizeText"), QLocale().formattedDataSize(fi.size()));
    }
    else
    {
        info.insert(QStringLiteral("container"), url.scheme().toUpper());
        info.insert(QStringLiteral("sizeText"), QStringLiteral("Stream"));
    }

    return info;
}
