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

#ifndef VLC_QT_SETTINGS_CONTROLLER_HPP
#define VLC_QT_SETTINGS_CONTROLLER_HPP

#ifdef HAVE_CONFIG_H
# include "config.h"
#endif

#include "qt.hpp"

#include <QObject>
#include <QString>
#include <QVariantList>

class SettingsController : public QObject
{
    Q_OBJECT

    // General / Startup / Notifications
    Q_PROPERTY(bool startPaused READ startPaused WRITE setStartPaused NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool pauseOnMinimize READ pauseOnMinimize WRITE setPauseOnMinimize NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int restorePlaybackPos READ restorePlaybackPos WRITE setRestorePlaybackPos NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool oneInstance READ oneInstance WRITE setOneInstance NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool resizeToVideo READ resizeToVideo WRITE setResizeToVideo NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int showNotification READ showNotification WRITE setShowNotification NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool networkMetadata READ networkMetadata WRITE setNetworkMetadata NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool saveRecentlyPlayed READ saveRecentlyPlayed WRITE setSaveRecentlyPlayed NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool checkUpdates READ checkUpdates WRITE setCheckUpdates NOTIFY settingsChanged FINAL)

    // Video & Playback
    Q_PROPERTY(QString videoOutput READ videoOutput WRITE setVideoOutput NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString hwDecoding READ hwDecoding WRITE setHwDecoding NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool skipFrames READ skipFrames WRITE setSkipFrames NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int deinterlace READ deinterlace WRITE setDeinterlace NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString deinterlaceMode READ deinterlaceMode WRITE setDeinterlaceMode NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool fullscreenOnStart READ fullscreenOnStart WRITE setFullscreenOnStart NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int hideCursorMs READ hideCursorMs WRITE setHideCursorMs NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool inputFastSeek READ inputFastSeek WRITE setInputFastSeek NOTIFY settingsChanged FINAL)

    // Audio
    Q_PROPERTY(QString audioOutput READ audioOutput WRITE setAudioOutput NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString audioLanguage READ audioLanguage WRITE setAudioLanguage NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool audioTimeStretch READ audioTimeStretch WRITE setAudioTimeStretch NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString replayGainMode READ replayGainMode WRITE setReplayGainMode NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int maxVolume READ maxVolume WRITE setMaxVolume NOTIFY settingsChanged FINAL)

    // Subtitles & OSD
    Q_PROPERTY(bool spuEnabled READ spuEnabled WRITE setSpuEnabled NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool osdEnabled READ osdEnabled WRITE setOsdEnabled NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool subAutodetect READ subAutodetect WRITE setSubAutodetect NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int subAutodetectFuzzy READ subAutodetectFuzzy WRITE setSubAutodetectFuzzy NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString subLanguage READ subLanguage WRITE setSubLanguage NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString subEncoding READ subEncoding WRITE setSubEncoding NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString subFont READ subFont WRITE setSubFont NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int subTextScale READ subTextScale WRITE setSubTextScale NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int subOutlineThickness READ subOutlineThickness WRITE setSubOutlineThickness NOTIFY settingsChanged FINAL)

    // Network & Streams
    Q_PROPERTY(int networkCachingMs READ networkCachingMs WRITE setNetworkCachingMs NOTIFY settingsChanged FINAL)
    Q_PROPERTY(int fileCachingMs READ fileCachingMs WRITE setFileCachingMs NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString httpProxy READ httpProxy WRITE setHttpProxy NOTIFY settingsChanged FINAL)
    Q_PROPERTY(bool rtspTcp READ rtspTcp WRITE setRtspTcp NOTIFY settingsChanged FINAL)

    // Snapshots & Recording
    Q_PROPERTY(QString snapshotFormat READ snapshotFormat WRITE setSnapshotFormat NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString snapshotDir READ snapshotDir WRITE setSnapshotDir NOTIFY settingsChanged FINAL)
    Q_PROPERTY(QString recordDir READ recordDir WRITE setRecordDir NOTIFY settingsChanged FINAL)

    // Theme Color Scheme & CSD helpers
    Q_PROPERTY(int colorSchemeIndex READ colorSchemeIndex WRITE setColorSchemeIndex NOTIFY colorSchemeIndexChanged FINAL)
    Q_PROPERTY(bool clientSideDecorationSetting READ clientSideDecorationSetting WRITE setClientSideDecorationSetting NOTIFY settingsChanged FINAL)

public:
    explicit SettingsController(qt_intf_t *p_intf, QObject *parent = nullptr);

    bool startPaused() const;
    bool pauseOnMinimize() const;
    int restorePlaybackPos() const;
    bool oneInstance() const;
    bool resizeToVideo() const;
    int showNotification() const;
    bool networkMetadata() const;
    bool saveRecentlyPlayed() const;
    bool checkUpdates() const;

    QString videoOutput() const;
    QString hwDecoding() const;
    bool skipFrames() const;
    int deinterlace() const;
    QString deinterlaceMode() const;
    bool fullscreenOnStart() const;
    int hideCursorMs() const;
    bool inputFastSeek() const;

    QString audioOutput() const;
    QString audioLanguage() const;
    bool audioTimeStretch() const;
    QString replayGainMode() const;
    int maxVolume() const;

    bool spuEnabled() const;
    bool osdEnabled() const;
    bool subAutodetect() const;
    int subAutodetectFuzzy() const;
    QString subLanguage() const;
    QString subEncoding() const;
    QString subFont() const;
    int subTextScale() const;
    int subOutlineThickness() const;

    int networkCachingMs() const;
    int fileCachingMs() const;
    QString httpProxy() const;
    bool rtspTcp() const;

    QString snapshotFormat() const;
    QString snapshotDir() const;
    QString recordDir() const;

    int colorSchemeIndex() const;
    bool clientSideDecorationSetting() const;

    Q_INVOKABLE QVariantList hotkeysList() const;
    Q_INVOKABLE void save();
    Q_INVOKABLE void resetAllDefaults();

public slots:
    void setStartPaused(bool v);
    void setPauseOnMinimize(bool v);
    void setRestorePlaybackPos(int v);
    void setOneInstance(bool v);
    void setResizeToVideo(bool v);
    void setShowNotification(int v);
    void setNetworkMetadata(bool v);
    void setSaveRecentlyPlayed(bool v);
    void setCheckUpdates(bool v);

    void setVideoOutput(const QString& v);
    void setHwDecoding(const QString& v);
    void setSkipFrames(bool v);
    void setDeinterlace(int v);
    void setDeinterlaceMode(const QString& v);
    void setFullscreenOnStart(bool v);
    void setHideCursorMs(int v);
    void setInputFastSeek(bool v);

    void setAudioOutput(const QString& v);
    void setAudioLanguage(const QString& v);
    void setAudioTimeStretch(bool v);
    void setReplayGainMode(const QString& v);
    void setMaxVolume(int v);

    void setSpuEnabled(bool v);
    void setOsdEnabled(bool v);
    void setSubAutodetect(bool v);
    void setSubAutodetectFuzzy(int v);
    void setSubLanguage(const QString& v);
    void setSubEncoding(const QString& v);
    void setSubFont(const QString& v);
    void setSubTextScale(int v);
    void setSubOutlineThickness(int v);

    void setNetworkCachingMs(int v);
    void setFileCachingMs(int v);
    void setHttpProxy(const QString& v);
    void setRtspTcp(bool v);

    void setSnapshotFormat(const QString& v);
    void setSnapshotDir(const QString& v);
    void setRecordDir(const QString& v);

    void setColorSchemeIndex(int idx);
    void setClientSideDecorationSetting(bool enabled);

signals:
    void settingsChanged();
    void colorSchemeIndexChanged();

private:
    bool readBool(const char* name, bool fallback = false) const;
    int readInt(const char* name, int fallback = 0) const;
    QString readStr(const char* name, const QString& fallback = QString()) const;
    void writeBool(const char* name, bool value);
    void writeInt(const char* name, int value);
    void writeStr(const char* name, const QString& value);

    qt_intf_t *m_intf = nullptr;
};

#endif // VLC_QT_SETTINGS_CONTROLLER_HPP
