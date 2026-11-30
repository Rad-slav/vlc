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

#include "dialogs/preferences/settings_controller.hpp"

#include "maininterface/mainctx.hpp"
#include "util/color_scheme_model.hpp"

#include <vlc_configuration.h>
#include <vlc_cxx_helpers.hpp>

#include <QSettings>

#include <iterator>

SettingsController::SettingsController(qt_intf_t *p_intf, QObject *parent)
    : QObject(parent)
    , m_intf(p_intf)
{
}

bool SettingsController::readBool(const char* name, bool fallback) const
{
    if (!config_FindConfig(name))
        return fallback;
    return config_GetInt(name) != 0;
}

int SettingsController::readInt(const char* name, int fallback) const
{
    if (!config_FindConfig(name))
        return fallback;
    return static_cast<int>(config_GetInt(name));
}

QString SettingsController::readStr(const char* name, const QString& fallback) const
{
    if (!config_FindConfig(name))
        return fallback;
    auto raw = vlc::wrap_cptr(config_GetPsz(name));
    return raw ? QString::fromUtf8(raw.get()) : fallback;
}

void SettingsController::writeBool(const char* name, bool value)
{
    if (!config_FindConfig(name))
        return;
    config_PutInt(name, value ? 1 : 0);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit settingsChanged();
}

void SettingsController::writeInt(const char* name, int value)
{
    if (!config_FindConfig(name))
        return;
    config_PutInt(name, value);
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit settingsChanged();
}

void SettingsController::writeStr(const char* name, const QString& value)
{
    if (!config_FindConfig(name))
        return;
    config_PutPsz(name, value.toUtf8().constData());
    if (m_intf)
        config_SaveConfigFile(m_intf);
    emit settingsChanged();
}

bool SettingsController::startPaused() const { return readBool("start-paused", false); }
bool SettingsController::pauseOnMinimize() const { return readBool("qt-pause-minimized", false); }
int SettingsController::restorePlaybackPos() const { return readInt("restore-playback-pos", 0); }
bool SettingsController::oneInstance() const { return readBool("one-instance", false); }
bool SettingsController::resizeToVideo() const { return readBool("qt-video-autoresize", true); }
int SettingsController::showNotification() const { return readInt("qt-notification", 1); }
bool SettingsController::networkMetadata() const { return readBool("metadata-network-access", true); }
bool SettingsController::saveRecentlyPlayed() const { return readBool("save-recentplay", true); }
bool SettingsController::checkUpdates() const { return readBool("qt-updates-notif", true); }

QString SettingsController::videoOutput() const { return readStr("vout"); }
QString SettingsController::hwDecoding() const { return readStr("dec-dev"); }
bool SettingsController::skipFrames() const { return readBool("skip-frames", true); }
int SettingsController::deinterlace() const { return readInt("deinterlace", -1); }
QString SettingsController::deinterlaceMode() const { return readStr("deinterlace-mode", QStringLiteral("auto")); }
bool SettingsController::fullscreenOnStart() const { return readBool("fullscreen", false); }
int SettingsController::hideCursorMs() const { return readInt("mouse-hide-timeout", 1000); }
bool SettingsController::inputFastSeek() const { return readBool("input-fast-seek", false); }

QString SettingsController::audioOutput() const { return readStr("aout"); }
QString SettingsController::audioLanguage() const { return readStr("audio-language"); }
bool SettingsController::audioTimeStretch() const { return readBool("audio-time-stretch", true); }
QString SettingsController::replayGainMode() const { return readStr("audio-replay-gain-mode", QStringLiteral("none")); }
int SettingsController::maxVolume() const { return readInt("qt-max-volume", 125); }

bool SettingsController::spuEnabled() const { return readBool("spu", true); }
bool SettingsController::osdEnabled() const { return readBool("osd", true); }
bool SettingsController::subAutodetect() const { return readBool("sub-autodetect-file", true); }
int SettingsController::subAutodetectFuzzy() const { return readInt("sub-autodetect-fuzzy", 3); }
QString SettingsController::subLanguage() const { return readStr("sub-language"); }
QString SettingsController::subEncoding() const { return readStr("subsdec-encoding", QStringLiteral("Default")); }
QString SettingsController::subFont() const { return readStr("freetype-font", QStringLiteral("Inter")); }
int SettingsController::subTextScale() const { return readInt("sub-text-scale", 100); }
int SettingsController::subOutlineThickness() const { return readInt("freetype-outline-thickness", 4); }

int SettingsController::networkCachingMs() const { return readInt("network-caching", 1000); }
int SettingsController::fileCachingMs() const { return readInt("file-caching", 300); }
QString SettingsController::httpProxy() const { return readStr("http-proxy"); }
bool SettingsController::rtspTcp() const { return readBool("rtsp-tcp", false); }

QString SettingsController::snapshotFormat() const { return readStr("snapshot-format", QStringLiteral("png")); }
QString SettingsController::snapshotDir() const { return readStr("snapshot-path"); }
QString SettingsController::recordDir() const { return readStr("input-record-path"); }

int SettingsController::colorSchemeIndex() const
{
    if (m_intf && m_intf->p_mi && m_intf->p_mi->getColorScheme())
        return m_intf->p_mi->getColorScheme()->currentIndex();
    return 0;
}

bool SettingsController::clientSideDecorationSetting() const
{
    return !readBool("qt-titlebar", true);
}

void SettingsController::setStartPaused(bool v) { writeBool("start-paused", v); }
void SettingsController::setPauseOnMinimize(bool v) { writeBool("qt-pause-minimized", v); }
void SettingsController::setRestorePlaybackPos(int v) { writeInt("restore-playback-pos", qBound(0, v, 2)); }
void SettingsController::setOneInstance(bool v) { writeBool("one-instance", v); }
void SettingsController::setResizeToVideo(bool v) { writeBool("qt-video-autoresize", v); }
void SettingsController::setShowNotification(int v) { writeInt("qt-notification", qBound(0, v, 2)); }
void SettingsController::setNetworkMetadata(bool v) { writeBool("metadata-network-access", v); }
void SettingsController::setSaveRecentlyPlayed(bool v) { writeBool("save-recentplay", v); }
void SettingsController::setCheckUpdates(bool v) { writeBool("qt-updates-notif", v); }

void SettingsController::setVideoOutput(const QString& v) { writeStr("vout", v); }
void SettingsController::setHwDecoding(const QString& v) { writeStr("dec-dev", v); }
void SettingsController::setSkipFrames(bool v) { writeBool("skip-frames", v); }
void SettingsController::setDeinterlace(int v) { writeInt("deinterlace", v); }
void SettingsController::setDeinterlaceMode(const QString& v) { writeStr("deinterlace-mode", v); }
void SettingsController::setFullscreenOnStart(bool v) { writeBool("fullscreen", v); }
void SettingsController::setHideCursorMs(int v) { writeInt("mouse-hide-timeout", qBound(0, v, 60000)); }
void SettingsController::setInputFastSeek(bool v) { writeBool("input-fast-seek", v); }

void SettingsController::setAudioOutput(const QString& v) { writeStr("aout", v); }
void SettingsController::setAudioLanguage(const QString& v) { writeStr("audio-language", v); }
void SettingsController::setAudioTimeStretch(bool v) { writeBool("audio-time-stretch", v); }
void SettingsController::setReplayGainMode(const QString& v) { writeStr("audio-replay-gain-mode", v); }
void SettingsController::setMaxVolume(int v) { writeInt("qt-max-volume", qBound(60, v, 300)); }

void SettingsController::setSpuEnabled(bool v) { writeBool("spu", v); }
void SettingsController::setOsdEnabled(bool v) { writeBool("osd", v); }
void SettingsController::setSubAutodetect(bool v) { writeBool("sub-autodetect-file", v); }
void SettingsController::setSubAutodetectFuzzy(int v) { writeInt("sub-autodetect-fuzzy", qBound(0, v, 4)); }
void SettingsController::setSubLanguage(const QString& v) { writeStr("sub-language", v); }
void SettingsController::setSubEncoding(const QString& v) { writeStr("subsdec-encoding", v); }
void SettingsController::setSubFont(const QString& v) { writeStr("freetype-font", v); }
void SettingsController::setSubTextScale(int v) { writeInt("sub-text-scale", qBound(10, v, 500)); }
void SettingsController::setSubOutlineThickness(int v) { writeInt("freetype-outline-thickness", qBound(0, v, 50)); }

void SettingsController::setNetworkCachingMs(int v) { writeInt("network-caching", qBound(0, v, 60000)); }
void SettingsController::setFileCachingMs(int v) { writeInt("file-caching", qBound(0, v, 60000)); }
void SettingsController::setHttpProxy(const QString& v) { writeStr("http-proxy", v); }
void SettingsController::setRtspTcp(bool v) { writeBool("rtsp-tcp", v); }

void SettingsController::setSnapshotFormat(const QString& v) { writeStr("snapshot-format", v); }
void SettingsController::setSnapshotDir(const QString& v) { writeStr("snapshot-path", v); }
void SettingsController::setRecordDir(const QString& v) { writeStr("input-record-path", v); }

void SettingsController::setColorSchemeIndex(int idx)
{
    if (!m_intf || !m_intf->p_mi || !m_intf->p_mi->getColorScheme())
        return;
    const int bounded = qBound(0, idx, 2);
    m_intf->p_mi->getColorScheme()->setCurrentIndex(bounded);
    if (m_intf->mainSettings)
        m_intf->mainSettings->setValue(QStringLiteral("MainWindow/color-scheme-index"), bounded);
    emit colorSchemeIndexChanged();
}

void SettingsController::setClientSideDecorationSetting(bool enabled)
{
    writeBool("qt-titlebar", !enabled);
    if (m_intf && m_intf->p_mi)
        m_intf->p_mi->reloadPrefs();
}

QVariantList SettingsController::hotkeysList() const
{
    struct HotkeyEntry {
        const char* category;
        const char* action;
        const char* configKey;
        const char* fallbackBinding;
    };

    static constexpr HotkeyEntry kEntries[] = {
        { "Playback",  "Play / Pause",             "key-play-pause",       "Space" },
        { "Playback",  "Stop playback",            "key-stop",             "S" },
        { "Playback",  "Next track / chapter",     "key-next",             "N" },
        { "Playback",  "Previous track / chapter", "key-prev",             "P" },
        { "Playback",  "Faster playback rate",     "key-rate-faster-fine", "]" },
        { "Playback",  "Slower playback rate",     "key-rate-slower-fine", "[" },
        { "Playback",  "Reset normal speed",       "key-rate-normal",      "=" },
        { "Playback",  "Next frame step",          "key-frame-next",       "E" },
        { "Playback",  "Loop toggle",              "key-loop",             "L" },
        { "Seek",      "Short jump forward",       "key-jump+short",       "Alt+Right" },
        { "Seek",      "Short jump backward",      "key-jump-short",       "Alt+Left" },
        { "Seek",      "Medium jump forward",      "key-jump+medium",      "Ctrl+Right" },
        { "Seek",      "Medium jump backward",     "key-jump-medium",      "Ctrl+Left" },
        { "Audio",     "Volume up",                "key-vol-up",           "Ctrl+Up" },
        { "Audio",     "Volume down",              "key-vol-down",         "Ctrl+Down" },
        { "Audio",     "Mute audio",               "key-vol-mute",         "M" },
        { "Audio",     "Cycle audio track",        "key-audio-track",      "B" },
        { "Subtitles", "Cycle subtitle track",     "key-subtrack",         "V" },
        { "Subtitles", "Subtitle delay down",      "key-subdelay-down",    "G" },
        { "Subtitles", "Subtitle delay up",        "key-subdelay-up",      "H" },
        { "Video",     "Toggle fullscreen",        "key-toggle-fullscreen","F" },
        { "Video",     "Take snapshot",            "key-snapshot",         "Shift+S" },
        { "Video",     "Record media",             "key-record",           "Shift+R" },
        { "Video",     "Cycle aspect ratio",       "key-aspect-ratio",     "A" },
        { "Video",     "Cycle crop",               "key-crop",             "C" },
        { "Interface", "Bookmarks & Chapters",     "",                     "Ctrl+B" },
        { "Interface", "Toggle Hide Interface",    "",                     "Ctrl+H" },
        { "Interface", "Toggle Play Queue",        "",                     "Ctrl+L" },
        { "Interface", "Preferences / Settings",   "",                     "Ctrl+P" },
        { "Interface", "Classic Expert Tree",      "",                     "Ctrl+Shift+P" },
        { "Interface", "Quit VLC",                 "key-quit",             "Ctrl+Q" },
    };

    QVariantList list;
    list.reserve(static_cast<qsizetype>(std::size(kEntries)));
    for (const auto& entry : kEntries)
    {
        QString keyStr = QString::fromLatin1(entry.fallbackBinding);
        if (entry.configKey[0] != '\0')
        {
            const QString cfg = readStr(entry.configKey);
            if (!cfg.isEmpty())
                keyStr = cfg;
        }
        QVariantMap map;
        map.insert(QStringLiteral("category"), QString::fromLatin1(entry.category));
        map.insert(QStringLiteral("action"), QString::fromLatin1(entry.action));
        map.insert(QStringLiteral("key"), keyStr);
        map.insert(QStringLiteral("configKey"), QString::fromLatin1(entry.configKey));
        list.append(map);
    }
    return list;
}

void SettingsController::save()
{
    if (m_intf)
        config_SaveConfigFile(m_intf);
}

void SettingsController::resetAllDefaults()
{
    config_ResetAll();
    if (m_intf)
        config_SaveConfigFile(m_intf);
    if (m_intf && m_intf->p_mi)
    {
        m_intf->p_mi->setAccentColor(QStringLiteral("default"));
        m_intf->p_mi->reloadPrefs();
    }
    emit settingsChanged();
    emit colorSchemeIndexChanged();
}
