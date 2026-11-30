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

#ifndef VLC_PLAYER_INSPECTOR_CONTROLLER_HPP
#define VLC_PLAYER_INSPECTOR_CONTROLLER_HPP

#ifdef HAVE_CONFIG_H
# include "config.h"
#endif

#include "qt.hpp"

#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>

class PlayerInspectorController : public QObject
{
    Q_OBJECT

    // Subtitle appearance & defaults
    Q_PROPERTY(QString subtitleFont READ subtitleFont WRITE setSubtitleFont NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(int subtitleRelSize READ subtitleRelSize WRITE setSubtitleRelSize NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(int subtitleExactSize READ subtitleExactSize WRITE setSubtitleExactSize NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(bool subtitleUseExactSize READ subtitleUseExactSize WRITE setSubtitleUseExactSize NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(int subtitleOutline READ subtitleOutline WRITE setSubtitleOutline NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(QString subtitlePreferredLanguage READ subtitlePreferredLanguage WRITE setSubtitlePreferredLanguage NOTIFY subtitleStyleChanged FINAL)
    Q_PROPERTY(QVariantList showPresets READ showPresets NOTIFY showPresetsChanged FINAL)

    // Audio equalizer (10 ISO bands)
    Q_PROPERTY(bool equalizerEnabled READ equalizerEnabled WRITE setEqualizerEnabled NOTIFY equalizerChanged FINAL)
    Q_PROPERTY(double equalizerPreamp READ equalizerPreamp WRITE setEqualizerPreamp NOTIFY equalizerChanged FINAL)
    Q_PROPERTY(QVariantList equalizerBands READ equalizerBands NOTIFY equalizerChanged FINAL)
    Q_PROPERTY(QString equalizerPreset READ equalizerPreset NOTIFY equalizerChanged FINAL)
    Q_PROPERTY(QStringList equalizerPresetNames READ equalizerPresetNames CONSTANT FINAL)

    // Video adjustments & transform
    Q_PROPERTY(bool videoAdjustEnabled READ videoAdjustEnabled WRITE setVideoAdjustEnabled NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(double brightness READ brightness WRITE setBrightness NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(double contrast READ contrast WRITE setContrast NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(double saturation READ saturation WRITE setSaturation NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(double hue READ hue WRITE setHue NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(double gamma READ gamma WRITE setGamma NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(QString videoPreset READ videoPreset NOTIFY videoAdjustChanged FINAL)
    Q_PROPERTY(QStringList videoPresetNames READ videoPresetNames CONSTANT FINAL)
    Q_PROPERTY(QString transformType READ transformType WRITE setTransformType NOTIFY videoAdjustChanged FINAL)

    // Playback helpers
    Q_PROPERTY(int sleepTimerMinutes READ sleepTimerMinutes NOTIFY sleepTimerChanged FINAL)
    Q_PROPERTY(int sleepTimerRemainingSec READ sleepTimerRemainingSec NOTIFY sleepTimerChanged FINAL)
    Q_PROPERTY(QVariantList bookmarks READ bookmarks NOTIFY bookmarksChanged FINAL)
    Q_PROPERTY(QVariantList siblingFiles READ siblingFiles NOTIFY siblingFilesChanged FINAL)

public:
    explicit PlayerInspectorController(qt_intf_t *p_intf, QObject *parent = nullptr);

    QString subtitleFont() const { return m_subtitleFont; }
    int subtitleRelSize() const { return m_subtitleRelSize; }
    int subtitleExactSize() const { return m_subtitleExactSize; }
    bool subtitleUseExactSize() const { return m_subtitleUseExactSize; }
    int subtitleOutline() const { return m_subtitleOutline; }
    QString subtitlePreferredLanguage() const { return m_subtitlePreferredLanguage; }
    QVariantList showPresets() const { return m_showPresets; }

    bool equalizerEnabled() const { return m_equalizerEnabled; }
    double equalizerPreamp() const { return m_equalizerPreamp; }
    QVariantList equalizerBands() const { return m_equalizerBands; }
    QString equalizerPreset() const { return m_equalizerPreset; }
    QStringList equalizerPresetNames() const;

    bool videoAdjustEnabled() const { return m_videoAdjustEnabled; }
    double brightness() const { return m_brightness; }
    double contrast() const { return m_contrast; }
    double saturation() const { return m_saturation; }
    double hue() const { return m_hue; }
    double gamma() const { return m_gamma; }
    QString videoPreset() const { return m_videoPreset; }
    QStringList videoPresetNames() const;
    QString transformType() const { return m_transformType; }

    int sleepTimerMinutes() const { return m_sleepTimerMinutes; }
    int sleepTimerRemainingSec() const { return m_sleepTimerRemainingSec; }
    QVariantList bookmarks() const { return m_bookmarks; }
    QVariantList siblingFiles() const { return m_siblingFiles; }

    // QML actions
    Q_INVOKABLE void saveShowPreset(const QString& name);
    Q_INVOKABLE void applyShowPreset(const QString& name);
    Q_INVOKABLE void deleteShowPreset(const QString& name);

    Q_INVOKABLE void setEqualizerBand(int index, double db);
    Q_INVOKABLE void applyEqualizerPreset(const QString& name);
    Q_INVOKABLE void resetAudio();

    Q_INVOKABLE void applyVideoPreset(const QString& name);
    Q_INVOKABLE void resetVideo();

    Q_INVOKABLE void setSleepTimer(int minutes);
    Q_INVOKABLE void seekToMs(qint64 timeMs);

    Q_INVOKABLE void refreshBookmarksForUrl(const QUrl& url);
    Q_INVOKABLE void addQuickBookmark(const QUrl& url, const QString& label = QString());
    Q_INVOKABLE void removeQuickBookmark(const QUrl& url, const QString& id);

    Q_INVOKABLE void refreshSiblingFiles(const QUrl& currentUrl);
    Q_INVOKABLE void openContainingFolder(const QUrl& currentUrl);
    Q_INVOKABLE QVariantMap mediaTechnicalInfo() const;

public slots:
    void setSubtitleFont(const QString& font);
    void setSubtitleRelSize(int relSize);
    void setSubtitleExactSize(int px);
    void setSubtitleUseExactSize(bool useExact);
    void setSubtitleOutline(int thickness);
    void setSubtitlePreferredLanguage(const QString& lang);

    void setEqualizerEnabled(bool enabled);
    void setEqualizerPreamp(double preampDb);

    void setVideoAdjustEnabled(bool enabled);
    void setBrightness(double val);
    void setContrast(double val);
    void setSaturation(double val);
    void setHue(double val);
    void setGamma(double val);
    void setTransformType(const QString& transform);

signals:
    void subtitleStyleChanged();
    void showPresetsChanged();
    void equalizerChanged();
    void videoAdjustChanged();
    void sleepTimerChanged();
    void bookmarksChanged();
    void siblingFilesChanged();

private:
    void loadFromConfig();
    void loadShowPresets();
    void saveShowPresets();
    void applyEqualizerState(bool saveConfig);
    void applyVideoState(bool saveConfig);
    static QString updateFilterChain(const QString& chain, const QString& filterName, bool enabled);
    static QString bookmarkSettingsKey(const QUrl& url);

    qt_intf_t *m_intf = nullptr;

    QString m_subtitleFont;
    int m_subtitleRelSize = 16;
    int m_subtitleExactSize = 0;
    bool m_subtitleUseExactSize = false;
    int m_subtitleOutline = 4;
    QString m_subtitlePreferredLanguage;
    QVariantList m_showPresets;

    bool m_equalizerEnabled = false;
    double m_equalizerPreamp = 0.0;
    QVariantList m_equalizerBands;
    QString m_equalizerPreset = QStringLiteral("Flat");

    bool m_videoAdjustEnabled = false;
    double m_brightness = 1.0;
    double m_contrast = 1.0;
    double m_saturation = 1.0;
    double m_hue = 0.0;
    double m_gamma = 1.0;
    QString m_videoPreset = QStringLiteral("Default");
    QString m_transformType;

    int m_sleepTimerMinutes = 0;
    int m_sleepTimerRemainingSec = 0;
    QTimer m_sleepTimer;
    QVariantList m_bookmarks;
    QVariantList m_siblingFiles;
};

#endif // VLC_PLAYER_INSPECTOR_CONTROLLER_HPP
