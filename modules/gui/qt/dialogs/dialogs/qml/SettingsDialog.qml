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

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

import VLC.MainInterface
import VLC.Dialogs
import VLC.Style
import VLC.Widgets as Widgets
import VLC.Util

FocusScope {
    id: root

    property int currentCategory: 0
    property string searchQuery: ""
    property bool showAdvanced: false

    readonly property var cfg: MainCtx.settingsController

    readonly property var categories: [
        { id: 0,  title: qsTr("Appearance"),            icon: VLCIcons.effect_filter,      keywords: "theme dark light accent color scale ui osd waveform timeline" },
        { id: 1,  title: qsTr("General"),               icon: VLCIcons.home,               keywords: "startup single instance resume recent wizard" },
        { id: 2,  title: qsTr("Interface & Layout"),    icon: VLCIcons.panel_left,         keywords: "csd menubar toolbar pin controls notifications" },
        { id: 3,  title: qsTr("Playback"),              icon: VLCIcons.play,               keywords: "pause minimize resize fast seek" },
        { id: 4,  title: qsTr("Video"),                 icon: VLCIcons.topbar_video,       keywords: "vout output hardware decoding dec-dev deinterlace fullscreen cursor skip frames" },
        { id: 5,  title: qsTr("Audio"),                 icon: VLCIcons.volume_high,        keywords: "aout output language stretch replay gain volume max" },
        { id: 6,  title: qsTr("Subtitles & OSD"),       icon: VLCIcons.audiosub,           keywords: "subtitles fuzzy autodetect matching language font scale outline osd" },
        { id: 7,  title: qsTr("Library & Folders"),     icon: VLCIcons.ic_fluent_folder_open_24_regular, keywords: "media library scan folders" },
        { id: 8,  title: qsTr("Hotkeys"),               icon: VLCIcons.playlist,           keywords: "hotkeys keyboard shortcuts keybindings" },
        { id: 9,  title: qsTr("Network & Streams"),     icon: VLCIcons.topbar_network,     keywords: "caching buffer proxy rtsp tcp network file" },
        { id: 10, title: qsTr("Snapshots & Recording"), icon: VLCIcons.record,             keywords: "snapshot format png jpg folder record directory" },
        { id: 11, title: qsTr("Privacy & Updates"),     icon: VLCIcons.info,               keywords: "privacy metadata network updates check" },
        { id: 12, title: qsTr("Advanced / Expert"),     icon: VLCIcons.settings,           keywords: "reset defaults expert classic preferences tree" }
    ]

    function matchesSearch(catIndex, extraTerms) {
        const q = searchQuery.trim().toLowerCase()
        if (q.length === 0)
            return currentCategory === catIndex
        const c = categories[catIndex]
        const haystack = (c.title + " " + c.keywords + " " + (extraTerms || "")).toLowerCase()
        return haystack.includes(q)
    }

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    focus: true
    Keys.onEscapePressed: MainCtx.settingsOpen = false

    component InfoBadge : Widgets.IconToolButton {
        property string hint: ""
        text: VLCIcons.info
        font.pixelSize: VLCStyle.icon_small
        description: hint
        enabled: true
        onClicked: {}
    }

    // Dim scrim
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha("#000000", 0.58)

        MouseArea {
            anchors.fill: parent
            onClicked: MainCtx.settingsOpen = false
        }
    }

    // Modal window surface
    Rectangle {
        id: dialogCard

        anchors.centerIn: parent
        width: Math.min(parent.width - VLCStyle.margin_xxlarge * 2, VLCStyle.dp(960, VLCStyle.scale))
        height: Math.min(parent.height - VLCStyle.margin_xxlarge * 2, VLCStyle.dp(660, VLCStyle.scale))

        radius: VLCStyle.radius_large
        color: theme.bg.primary
        border.width: VLCStyle.dp(1, VLCStyle.scale)
        border.color: theme.border
        clip: true

        // Absorb backdrop clicks inside dialog
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Top header + search
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.dp(56, VLCStyle.scale)
                color: theme.bg.secondary

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: VLCStyle.margin_large
                    anchors.rightMargin: VLCStyle.margin_normal
                    spacing: VLCStyle.margin_normal

                    Widgets.SubtitleLabel {
                        text: qsTr("Settings")
                        font.family: VLCStyle.fontFamilyUI
                        font.weight: Font.DemiBold
                        color: theme.fg.primary
                    }

                    Widgets.TextFieldExt {
                        id: searchInput
                        Layout.fillWidth: true
                        Layout.maximumWidth: VLCStyle.dp(360, VLCStyle.scale)
                        placeholderText: qsTr("Search across all settings & hotkeys...")
                        text: root.searchQuery
                        onTextChanged: root.searchQuery = text
                    }

                    Item { Layout.fillWidth: true }

                    Widgets.ButtonExt {
                        text: qsTr("Classic Preferences...")
                        onClicked: {
                            MainCtx.settingsOpen = false
                            DialogsProvider.prefsDialog()
                        }
                    }

                    Widgets.IconToolButton {
                        text: VLCIcons.close
                        description: qsTr("Close Settings (Esc)")
                        onClicked: MainCtx.settingsOpen = false
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.dp(1, VLCStyle.scale)
                color: theme.separator
            }

            // Left rail + right content
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // 13-category sidebar rail
                Rectangle {
                    Layout.preferredWidth: VLCStyle.dp(224, VLCStyle.scale)
                    Layout.fillHeight: true
                    color: theme.bg.secondary.alpha(0.55)

                    ListView {
                        anchors.fill: parent
                        anchors.margins: VLCStyle.margin_xsmall
                        clip: true
                        model: root.categories
                        spacing: VLCStyle.dp(2, VLCStyle.scale)
                        T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                        delegate: T.AbstractButton {
                            required property var modelData
                            required property int index

                            readonly property bool active: root.searchQuery.trim().length === 0
                                                           && root.currentCategory === index

                            width: ListView.view.width
                            height: VLCStyle.dp(34, VLCStyle.scale)
                            hoverEnabled: true
                            onClicked: {
                                searchInput.clear()
                                root.currentCategory = index
                            }

                            background: Rectangle {
                                radius: VLCStyle.radius_normal
                                color: active ? theme.accent.alpha(0.16)
                                              : (parent.hovered ? theme.bg.secondary : "transparent")
                                border.width: active ? VLCStyle.dp(1, VLCStyle.scale) : 0
                                border.color: theme.accent
                            }

                            contentItem: RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: VLCStyle.margin_small
                                anchors.rightMargin: VLCStyle.margin_small
                                spacing: VLCStyle.margin_small

                                Widgets.IconLabel {
                                    text: modelData.icon
                                    font.pixelSize: VLCStyle.icon_small
                                    color: active ? theme.accent : theme.fg.secondary
                                }

                                T.Label {
                                    Layout.fillWidth: true
                                    text: modelData.title
                                    elide: Text.ElideRight
                                    font.family: VLCStyle.fontFamilyUI
                                    font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                                    font.weight: active ? Font.DemiBold : Font.Normal
                                    color: active ? theme.accent : theme.fg.primary
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.preferredWidth: VLCStyle.dp(1, VLCStyle.scale)
                    Layout.fillHeight: true
                    color: theme.separator
                }

                // Main scroll content
                Flickable {
                    id: settingsFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: width
                    contentHeight: mainCol.implicitHeight + VLCStyle.margin_large * 2
                    boundsBehavior: Flickable.StopAtBounds
                    T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                    ColumnLayout {
                        id: mainCol
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: VLCStyle.margin_large
                        spacing: VLCStyle.margin_large

                        // ---- 0. Appearance ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(0)

                            Widgets.SubtitleLabel { text: qsTr("Appearance"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Theme Mode"); color: theme.fg.primary }
                                Row {
                                    spacing: VLCStyle.margin_xxsmall
                                    Repeater {
                                        model: [
                                            { label: qsTr("System"), idx: 0 },
                                            { label: qsTr("Light"),  idx: 1 },
                                            { label: qsTr("Dark"),   idx: 2 }
                                        ]
                                        delegate: Widgets.ButtonExt {
                                            required property var modelData
                                            text: modelData.label
                                            checked: root.cfg.colorSchemeIndex === modelData.idx
                                            onClicked: root.cfg.setColorSchemeIndex(modelData.idx)
                                        }
                                    }
                                }
                            }

                            Widgets.CaptionLabel { text: qsTr("Accent Color (9 Presets + Custom Hex)"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: VLCStyle.margin_xsmall

                                Repeater {
                                    model: MainCtx.accentPresets
                                    delegate: T.AbstractButton {
                                        required property var modelData
                                        readonly property bool isSelected: MainCtx.accentColor === modelData.key
                                        width: VLCStyle.dp(24, VLCStyle.scale)
                                        height: VLCStyle.dp(24, VLCStyle.scale)
                                        hoverEnabled: true
                                        onClicked: MainCtx.accentColor = modelData.key
                                        T.ToolTip.visible: hovered
                                        T.ToolTip.delay: VLCStyle.delayToolTipAppear
                                        T.ToolTip.text: modelData.name

                                        background: Rectangle {
                                            radius: VLCStyle.radius_small
                                            color: modelData.hex
                                            border.width: isSelected ? VLCStyle.dp(2, VLCStyle.scale) : VLCStyle.dp(1, VLCStyle.scale)
                                            border.color: isSelected ? theme.fg.primary : Qt.alpha("#000000", 0.25)
                                        }
                                    }
                                }

                                Widgets.TextFieldExt {
                                    id: hexField
                                    Layout.preferredWidth: VLCStyle.dp(106, VLCStyle.scale)
                                    placeholderText: "#FF8800"
                                    text: MainCtx.accentColor.startsWith("#") ? MainCtx.accentColor : ""
                                    onEditingFinished: {
                                        const t = text.trim()
                                        if (/^#[0-9A-Fa-f]{6}$/.test(t))
                                            MainCtx.accentColor = t
                                    }
                                }

                                Widgets.ButtonExt {
                                    text: qsTr("Apply Hex")
                                    enabled: /^#[0-9A-Fa-f]{6}$/.test(hexField.text.trim())
                                    onClicked: MainCtx.accentColor = hexField.text.trim()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Interface Scale (%1%)").arg(Math.round(MainCtx.getIntfUserScaleFactor() * 100)); color: theme.fg.primary }
                                Widgets.ButtonExt { text: "-"; onClicked: MainCtx.incrementIntfUserScaleFactor(false) }
                                Widgets.ButtonExt { text: qsTr("100%"); onClicked: MainCtx.setIntfUserScaleFactor(1.0) }
                                Widgets.ButtonExt { text: "+"; onClicked: MainCtx.incrementIntfUserScaleFactor(true) }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Show Keyboard Shortcut Pressed in OSD"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: MainCtx.showShortcutInOsd; onToggled: MainCtx.showShortcutInOsd = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Show Audio Waveform on Seekbar"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: MainCtx.showSeekWaveform; onToggled: MainCtx.showSeekWaveform = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Show Subtitle Timeline Strip Above ControlBar"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: MainCtx.showSubtitleTimeline; onToggled: MainCtx.showSubtitleTimeline = checked }
                            }
                        }

                        // ---- 1. General ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(1)

                            Widgets.SubtitleLabel { text: qsTr("General"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Allow only one running instance"); color: theme.fg.primary }
                                InfoBadge { hint: qsTr("Reuse the existing VLC window when opening new files.") }
                                Widgets.CheckBoxExt { checked: root.cfg.oneInstance; onToggled: root.cfg.oneInstance = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Resume Playback Position"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    textRole: "label"
                                    valueRole: "val"
                                    model: [
                                        { label: qsTr("Ask"),    val: 0 },
                                        { label: qsTr("Never"),  val: 1 },
                                        { label: qsTr("Always"), val: 2 }
                                    ]
                                    Component.onCompleted: currentIndex = Math.max(0, indexOfValue(root.cfg.restorePlaybackPos))
                                    onActivated: root.cfg.restorePlaybackPos = currentValue
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Save recently played items"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.saveRecentlyPlayed; onToggled: root.cfg.saveRecentlyPlayed = checked }
                            }

                            Widgets.ButtonExt {
                                text: qsTr("Open Onboarding Setup Wizard...")
                                onClicked: {
                                    MainCtx.settingsOpen = false
                                    DialogsProvider.firstRunDialog()
                                }
                            }
                        }

                        // ---- 2. Interface & Layout ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(2)

                            Widgets.SubtitleLabel { text: qsTr("Interface & Layout"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Modern Window Frame (Client-Side Decoration)"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.clientSideDecorationSetting; onToggled: root.cfg.clientSideDecorationSetting = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Show Classic Menu Bar"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: MainCtx.hasToolbarMenu; onToggled: MainCtx.hasToolbarMenu = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Pin Video Controls Outside Frame"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: MainCtx.pinVideoControls; onToggled: MainCtx.pinVideoControls = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Now-Playing Desktop Notifications"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    textRole: "label"
                                    valueRole: "val"
                                    model: [
                                        { label: qsTr("Never"),          val: 0 },
                                        { label: qsTr("When Minimized"), val: 1 },
                                        { label: qsTr("Always"),         val: 2 }
                                    ]
                                    Component.onCompleted: currentIndex = Math.max(0, indexOfValue(root.cfg.showNotification))
                                    onActivated: root.cfg.showNotification = currentValue
                                }
                            }

                            Widgets.ButtonExt {
                                text: qsTr("Customize Player Toolbar Layout...")
                                onClicked: {
                                    MainCtx.settingsOpen = false
                                    DialogsProvider.showToolbarEditorDialog()
                                }
                            }
                        }

                        // ---- 3. Playback ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(3)

                            Widgets.SubtitleLabel { text: qsTr("Playback"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Start playback paused on first frame"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.startPaused; onToggled: root.cfg.startPaused = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Pause video automatically when minimized"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.pauseOnMinimize; onToggled: root.cfg.pauseOnMinimize = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Resize window to native video dimensions"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.resizeToVideo; onToggled: root.cfg.resizeToVideo = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Prefer fast seeking (keyframe aligned)"); color: theme.fg.primary }
                                InfoBadge { hint: qsTr("Seeks faster on large MKV/MP4 files but lands on nearest keyframe.") }
                                Widgets.CheckBoxExt { checked: root.cfg.inputFastSeek; onToggled: root.cfg.inputFastSeek = checked }
                            }
                        }

                        // ---- 4. Video ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(4)

                            Widgets.SubtitleLabel { text: qsTr("Video"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Fullscreen on startup"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.fullscreenOnStart; onToggled: root.cfg.fullscreenOnStart = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Deinterlacing"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    textRole: "label"
                                    valueRole: "val"
                                    model: [
                                        { label: qsTr("Automatic"), val: -1 },
                                        { label: qsTr("Off"),       val: 0  },
                                        { label: qsTr("On"),        val: 1  }
                                    ]
                                    Component.onCompleted: currentIndex = Math.max(0, indexOfValue(root.cfg.deinterlace))
                                    onActivated: root.cfg.deinterlace = currentValue
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Deinterlace Mode"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    model: ["auto", "blend", "bob", "linear", "yadif", "yadif2x", "phosphor", "ivtc"]
                                    Component.onCompleted: currentIndex = Math.max(0, model.indexOf(root.cfg.deinterlaceMode))
                                    onActivated: root.cfg.deinterlaceMode = currentText
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Hide Mouse Cursor After (ms)"); color: theme.fg.primary }
                                Widgets.SpinBoxExt {
                                    from: 0; to: 10000; stepSize: 250
                                    value: root.cfg.hideCursorMs
                                    onValueModified: root.cfg.hideCursorMs = value
                                }
                            }

                            // Expandable Advanced Disclosure
                            Widgets.ButtonExt {
                                text: root.showAdvanced ? qsTr("Hide Advanced Video Options") : qsTr("Show Advanced Video Options")
                                onClicked: root.showAdvanced = !root.showAdvanced
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: VLCStyle.margin_xsmall
                                visible: root.showAdvanced

                                RowLayout {
                                    Layout.fillWidth: true
                                    Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Hardware Decoding Backend (dec-dev)"); color: theme.fg.primary }
                                    InfoBadge { hint: qsTr("Leave empty for Automatic; e.g. any, d3d11va, vaapi, nvdec, none.") }
                                    Widgets.TextFieldExt {
                                        Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                        text: root.cfg.hwDecoding
                                        placeholderText: qsTr("Automatic")
                                        onEditingFinished: root.cfg.hwDecoding = text.trim()
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Video Output Module (vout)"); color: theme.fg.primary }
                                    Widgets.TextFieldExt {
                                        Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                        text: root.cfg.videoOutput
                                        placeholderText: qsTr("Automatic")
                                        onEditingFinished: root.cfg.videoOutput = text.trim()
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Allow skipping frames on slow hardware"); color: theme.fg.primary }
                                    Widgets.CheckBoxExt { checked: root.cfg.skipFrames; onToggled: root.cfg.skipFrames = checked }
                                }
                            }
                        }

                        // ---- 5. Audio ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(5)

                            Widgets.SubtitleLabel { text: qsTr("Audio"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Pitch-preserving speed time-stretch"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.audioTimeStretch; onToggled: root.cfg.audioTimeStretch = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Replay Gain Normalization"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    textRole: "label"
                                    valueRole: "val"
                                    model: [
                                        { label: qsTr("None"),  val: "none"  },
                                        { label: qsTr("Track"), val: "track" },
                                        { label: qsTr("Album"), val: "album" }
                                    ]
                                    Component.onCompleted: currentIndex = Math.max(0, indexOfValue(root.cfg.replayGainMode))
                                    onActivated: root.cfg.replayGainMode = currentValue
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Maximum Overdrive Volume (%)"); color: theme.fg.primary }
                                Widgets.SpinBoxExt {
                                    from: 60; to: 300; stepSize: 5
                                    value: root.cfg.maxVolume
                                    onValueModified: root.cfg.maxVolume = value
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Preferred Audio Language"); color: theme.fg.primary }
                                Widgets.TextFieldExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    text: root.cfg.audioLanguage
                                    placeholderText: "eng, jpn, ..."
                                    onEditingFinished: root.cfg.audioLanguage = text.trim()
                                }
                            }
                        }

                        // ---- 6. Subtitles & OSD ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(6)

                            Widgets.SubtitleLabel { text: qsTr("Subtitles & OSD"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Enable Subtitle Rendering (SPU)"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.spuEnabled; onToggled: root.cfg.spuEnabled = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Enable On-Screen Display (OSD)"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.osdEnabled; onToggled: root.cfg.osdEnabled = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Auto-detect subtitle files"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.subAutodetect; onToggled: root.cfg.subAutodetect = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Subtitle File Matching Rule"); color: theme.fg.primary }
                                InfoBadge { hint: qsTr("Replaces VLC's cryptic 0-4 fuzzy number with plain matching modes.") }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(240, VLCStyle.scale)
                                    textRole: "label"
                                    valueRole: "val"
                                    model: [
                                        { label: qsTr("0 - Do not auto-load"),             val: 0 },
                                        { label: qsTr("1 - Exact filename match"),         val: 1 },
                                        { label: qsTr("2 - Filename + additional words"),  val: 2 },
                                        { label: qsTr("3 - Partial movie name match"),     val: 3 },
                                        { label: qsTr("4 - Load all subtitles in folder"), val: 4 }
                                    ]
                                    Component.onCompleted: currentIndex = Math.max(0, indexOfValue(root.cfg.subAutodetectFuzzy))
                                    onActivated: root.cfg.subAutodetectFuzzy = currentValue
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Preferred Subtitle Language"); color: theme.fg.primary }
                                Widgets.TextFieldExt {
                                    Layout.preferredWidth: VLCStyle.dp(180, VLCStyle.scale)
                                    text: root.cfg.subLanguage
                                    placeholderText: "eng, ..."
                                    onEditingFinished: root.cfg.subLanguage = text.trim()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Subtitle Scale (%)"); color: theme.fg.primary }
                                Widgets.SpinBoxExt {
                                    from: 25; to: 400; stepSize: 10
                                    value: root.cfg.subTextScale
                                    onValueModified: root.cfg.subTextScale = value
                                }
                            }
                        }

                        // ---- 7. Library & Folders ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(7)

                            Widgets.SubtitleLabel { text: qsTr("Library & Folders"); color: theme.fg.primary }

                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                color: theme.fg.secondary
                                text: MainCtx.mediaLibraryAvailable
                                      ? qsTr("Media Library is active and indexing configured media folders.")
                                      : qsTr("Media Library is currently disabled or unavailable in this build.")
                            }

                            Widgets.ButtonExt {
                                text: qsTr("Manage Monitored Folders & Media Library...")
                                onClicked: {
                                    MainCtx.settingsOpen = false
                                    DialogsProvider.prefsDialog()
                                }
                            }
                        }

                        // ---- 8. Hotkeys ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(8)

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.SubtitleLabel { Layout.fillWidth: true; text: qsTr("Hotkeys & Shortcuts"); color: theme.fg.primary }
                                Widgets.ButtonExt {
                                    text: qsTr("Rebind Hotkeys...")
                                    onClicked: {
                                        MainCtx.settingsOpen = false
                                        DialogsProvider.prefsDialog()
                                    }
                                }
                            }

                            Repeater {
                                model: root.cfg.hotkeysList()
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property string q: root.searchQuery.trim().toLowerCase()
                                    readonly property bool hit: q.length === 0
                                                                || modelData.action.toLowerCase().includes(q)
                                                                || modelData.key.toLowerCase().includes(q)
                                                                || modelData.category.toLowerCase().includes(q)
                                                                || root.categories[8].keywords.includes(q)
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: visible ? VLCStyle.dp(34, VLCStyle.scale) : 0
                                    visible: hit
                                    radius: VLCStyle.radius_small
                                    color: theme.bg.secondary.alpha(0.65)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: VLCStyle.margin_small
                                        anchors.rightMargin: VLCStyle.margin_small
                                        spacing: VLCStyle.margin_small

                                        T.Label {
                                            Layout.preferredWidth: VLCStyle.dp(82, VLCStyle.scale)
                                            text: modelData.category
                                            font.family: VLCStyle.fontFamilyUI
                                            font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
                                            color: theme.accent
                                        }

                                        T.Label {
                                            Layout.fillWidth: true
                                            text: modelData.action
                                            font.family: VLCStyle.fontFamilyUI
                                            font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                                            color: theme.fg.primary
                                            elide: Text.ElideRight
                                        }

                                        Rectangle {
                                            implicitWidth: keyLbl.implicitWidth + VLCStyle.margin_small * 2
                                            implicitHeight: VLCStyle.dp(22, VLCStyle.scale)
                                            radius: VLCStyle.radius_small
                                            color: theme.bg.primary
                                            border.width: VLCStyle.dp(1, VLCStyle.scale)
                                            border.color: theme.border

                                            T.Label {
                                                id: keyLbl
                                                anchors.centerIn: parent
                                                text: modelData.key
                                                font.family: VLCStyle.fontFamilyMono
                                                font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
                                                color: theme.fg.primary
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // ---- 9. Network & Streams ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(9)

                            Widgets.SubtitleLabel { text: qsTr("Network & Streams"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Network Caching Buffer (ms)"); color: theme.fg.primary }
                                Widgets.SpinBoxExt {
                                    from: 0; to: 30000; stepSize: 100
                                    value: root.cfg.networkCachingMs
                                    onValueModified: root.cfg.networkCachingMs = value
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Local File Caching Buffer (ms)"); color: theme.fg.primary }
                                Widgets.SpinBoxExt {
                                    from: 0; to: 10000; stepSize: 50
                                    value: root.cfg.fileCachingMs
                                    onValueModified: root.cfg.fileCachingMs = value
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Force RTSP over TCP"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.rtspTcp; onToggled: root.cfg.rtspTcp = checked }
                            }
                        }

                        // ---- 10. Snapshots & Recording ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(10)

                            Widgets.SubtitleLabel { text: qsTr("Snapshots & Recording"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Snapshot Image Format"); color: theme.fg.primary }
                                Widgets.ComboBoxExt {
                                    Layout.preferredWidth: VLCStyle.dp(160, VLCStyle.scale)
                                    model: ["png", "jpg", "tiff"]
                                    Component.onCompleted: currentIndex = Math.max(0, model.indexOf(root.cfg.snapshotFormat))
                                    onActivated: root.cfg.snapshotFormat = currentText
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Snapshot Directory"); color: theme.fg.primary }
                                Widgets.TextFieldExt {
                                    Layout.preferredWidth: VLCStyle.dp(260, VLCStyle.scale)
                                    text: root.cfg.snapshotDir
                                    placeholderText: qsTr("Default Pictures folder")
                                    onEditingFinished: root.cfg.snapshotDir = text.trim()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Recording Directory"); color: theme.fg.primary }
                                Widgets.TextFieldExt {
                                    Layout.preferredWidth: VLCStyle.dp(260, VLCStyle.scale)
                                    text: root.cfg.recordDir
                                    placeholderText: qsTr("Default Videos/Music folder")
                                    onEditingFinished: root.cfg.recordDir = text.trim()
                                }
                            }
                        }

                        // ---- 11. Privacy & Updates ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(11)

                            Widgets.SubtitleLabel { text: qsTr("Privacy & Updates"); color: theme.fg.primary }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Allow online metadata & album art lookup"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.networkMetadata; onToggled: root.cfg.networkMetadata = checked }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Automatically check for VLC updates"); color: theme.fg.primary }
                                Widgets.CheckBoxExt { checked: root.cfg.checkUpdates; onToggled: root.cfg.checkUpdates = checked }
                            }
                        }

                        // ---- 12. Advanced / Expert ----
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_small
                            visible: root.matchesSearch(12)

                            Widgets.SubtitleLabel { text: qsTr("Advanced & Expert Options"); color: theme.fg.primary }

                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                color: theme.fg.secondary
                                text: qsTr("Full module-level parameters and codec internals live in VLC's Classic Expert Tree.")
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: VLCStyle.margin_small

                                Widgets.ActionButtonPrimary {
                                    text: qsTr("Open Expert Preferences Tree...")
                                    onClicked: {
                                        MainCtx.settingsOpen = false
                                        DialogsProvider.prefsDialog()
                                    }
                                }

                                Widgets.ButtonExt {
                                    text: qsTr("Reset All Preferences to Default")
                                    onClicked: root.cfg.resetAllDefaults()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
