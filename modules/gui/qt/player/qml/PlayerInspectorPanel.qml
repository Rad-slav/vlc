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
import VLC.Player
import VLC.Dialogs
import VLC.Style
import VLC.Widgets as Widgets
import VLC.Util

FocusScope {
    id: root

    implicitWidth: VLCStyle.dp(344, VLCStyle.scale)

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    readonly property var inspector: MainCtx.inspectorController

    function _formatCountdown(sec) {
        const m = Math.floor(sec / 60)
        const s = sec % 60
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
    }

    Rectangle {
        anchors.fill: parent
        color: theme.bg.primary.alpha(theme.palette.isDark ? 0.94 : 0.97)
        border.width: VLCStyle.dp(1, VLCStyle.scale)
        border.color: theme.border
        radius: VLCStyle.radius_large

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: VLCStyle.margin_normal
            spacing: VLCStyle.margin_small

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xsmall

                Widgets.SubtitleLabel {
                    Layout.fillWidth: true
                    text: qsTr("Inspector")
                    font.family: VLCStyle.fontFamilyUI
                    font.weight: Font.DemiBold
                    color: theme.fg.primary
                }

                Widgets.IconToolButton {
                    text: VLCIcons.settings
                    description: qsTr("Full Effects & Filters Dialog")
                    onClicked: DialogsProvider.extendedDialog()
                }

                Widgets.IconToolButton {
                    text: VLCIcons.close
                    description: qsTr("Close Inspector")
                    onClicked: MainCtx.inspectorOpen = false
                }
            }

            // 4-tab switcher
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.dp(34, VLCStyle.scale)
                radius: VLCStyle.radius_normal
                color: theme.bg.secondary
                border.width: VLCStyle.dp(1, VLCStyle.scale)
                border.color: theme.border

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: VLCStyle.dp(3, VLCStyle.scale)
                    spacing: VLCStyle.dp(3, VLCStyle.scale)

                    Repeater {
                        model: [
                            qsTr("Subtitles"),
                            qsTr("Audio"),
                            qsTr("Video"),
                            qsTr("Playback")
                        ]

                        delegate: T.AbstractButton {
                            required property string modelData
                            required property int index

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            hoverEnabled: true
                            onClicked: MainCtx.inspectorTab = index

                            readonly property bool active: MainCtx.inspectorTab === index

                            background: Rectangle {
                                radius: VLCStyle.radius_small
                                color: active ? theme.accent
                                              : (parent.hovered ? theme.bg.primary.alpha(0.6) : "transparent")
                            }

                            contentItem: T.Label {
                                text: modelData
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.family: VLCStyle.fontFamilyUI
                                font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
                                font.weight: active ? Font.DemiBold : Font.Medium
                                color: active ? "#FFFFFF" : theme.fg.primary
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            // Scrollable tab content
            Flickable {
                id: scrollArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: contentColumn.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                ColumnLayout {
                    id: contentColumn
                    width: scrollArea.width - VLCStyle.dp(8, VLCStyle.scale)
                    spacing: VLCStyle.margin_small

                    // ================= TAB 0: SUBTITLES =================
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: VLCStyle.margin_small
                        visible: MainCtx.inspectorTab === 0

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xsmall

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: qsTr("Add File...")
                                iconTxt: VLCIcons.add
                                onClicked: DialogsProvider.loadSubtitlesFile()
                            }

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: qsTr("Download")
                                iconTxt: VLCIcons.ic_fluent_arrow_download_24_regular
                                onClicked: Player.openVLsub()
                            }
                        }

                        Widgets.MenuCaption {
                            text: qsTr("Active Track")
                            color: theme.fg.secondary
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(contentHeight, VLCStyle.dp(120, VLCStyle.scale))
                            clip: true
                            model: Player.subtitleTracks
                            delegate: Widgets.CheckedDelegate {
                                readonly property bool isModelChecked: model.checked
                                width: ListView.view.width
                                height: VLCStyle.dp(32, VLCStyle.scale)
                                text: model.display
                                font.family: VLCStyle.fontFamilyUI
                                font.pixelSize: VLCStyle.fontSize_normal
                                checked: model.checked
                                onIsModelCheckedChanged: {
                                    if (model.checked !== checked)
                                        checked = model.checked
                                }
                                onCheckedChanged: {
                                    if (model.checked !== checked)
                                        model.checked = checked
                                }
                            }
                        }

                        // Sync & FPS
                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Sync Delay")
                                color: theme.fg.primary
                            }
                            Widgets.CaptionLabel {
                                font.family: VLCStyle.fontFamilyMono
                                text: Player.subtitleDelayMS + " ms"
                                color: theme.fg.secondary
                            }
                            Widgets.ButtonExt {
                                text: qsTr("Reset")
                                onClicked: Player.subtitleDelayMS = 0
                            }
                        }

                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: -5000
                            to: 5000
                            stepSize: 50
                            value: Player.subtitleDelayMS
                            onMoved: Player.subtitleDelayMS = Math.round(value)
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Subtitle Timeline Strip")
                                color: theme.fg.primary
                            }
                            Widgets.CheckBoxExt {
                                checked: MainCtx.showSubtitleTimeline
                                onToggled: MainCtx.showSubtitleTimeline = checked
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: VLCStyle.dp(1, VLCStyle.scale)
                            color: theme.separator
                        }

                        // Appearance
                        Widgets.MenuCaption {
                            text: qsTr("Appearance")
                            color: theme.fg.secondary
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.preferredWidth: VLCStyle.dp(88, VLCStyle.scale)
                                text: qsTr("Font")
                                color: theme.fg.primary
                            }
                            Widgets.ComboBoxExt {
                                id: fontCombo
                                Layout.fillWidth: true
                                model: ["Inter", "Arial", "Segoe UI", "Roboto", "Noto Sans", "Consolas", "Georgia"]
                                currentIndex: {
                                    const idx = model.indexOf(inspector.subtitleFont)
                                    return idx >= 0 ? idx : 0
                                }
                                onActivated: inspector.subtitleFont = currentText
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Exact Pixel Size")
                                color: theme.fg.primary
                            }
                            Widgets.CheckBoxExt {
                                checked: inspector.subtitleUseExactSize
                                onToggled: inspector.subtitleUseExactSize = checked
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: !inspector.subtitleUseExactSize
                            Widgets.CaptionLabel {
                                Layout.preferredWidth: VLCStyle.dp(88, VLCStyle.scale)
                                text: qsTr("Relative Size")
                                color: theme.fg.primary
                            }
                            Widgets.ComboBoxExt {
                                Layout.fillWidth: true
                                textRole: "label"
                                valueRole: "val"
                                model: [
                                    { label: qsTr("Smaller"), val: 20 },
                                    { label: qsTr("Small"),   val: 18 },
                                    { label: qsTr("Normal"),  val: 16 },
                                    { label: qsTr("Large"),   val: 14 },
                                    { label: qsTr("Larger"),  val: 12 }
                                ]
                                Component.onCompleted: currentIndex = Math.max(0, indexOfValue(inspector.subtitleRelSize))
                                onActivated: inspector.subtitleRelSize = currentValue
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: inspector.subtitleUseExactSize
                            Widgets.CaptionLabel {
                                Layout.preferredWidth: VLCStyle.dp(88, VLCStyle.scale)
                                text: qsTr("Pixel Size")
                                color: theme.fg.primary
                            }
                            Widgets.SpinBoxExt {
                                Layout.fillWidth: true
                                from: 8
                                to: 96
                                value: inspector.subtitleExactSize > 0 ? inspector.subtitleExactSize : 28
                                onValueModified: inspector.subtitleExactSize = value
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.preferredWidth: VLCStyle.dp(88, VLCStyle.scale)
                                text: qsTr("Outline")
                                color: theme.fg.primary
                            }
                            Widgets.ComboBoxExt {
                                Layout.fillWidth: true
                                textRole: "label"
                                valueRole: "val"
                                model: [
                                    { label: qsTr("None"),   val: 0 },
                                    { label: qsTr("Thin"),   val: 2 },
                                    { label: qsTr("Normal"), val: 4 },
                                    { label: qsTr("Thick"),  val: 6 }
                                ]
                                Component.onCompleted: currentIndex = Math.max(0, indexOfValue(inspector.subtitleOutline))
                                onActivated: inspector.subtitleOutline = currentValue
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: VLCStyle.dp(1, VLCStyle.scale)
                            color: theme.separator
                        }

                        // Show Presets
                        Widgets.MenuCaption {
                            text: qsTr("Show Presets")
                            color: theme.fg.secondary
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xsmall

                            Widgets.TextFieldExt {
                                id: presetNameField
                                Layout.fillWidth: true
                                placeholderText: qsTr("Preset name (e.g. Anime)")
                            }

                            Widgets.ActionButtonPrimary {
                                text: qsTr("Save")
                                enabled: presetNameField.text.trim().length > 0
                                onClicked: {
                                    inspector.saveShowPreset(presetNameField.text)
                                    presetNameField.clear()
                                }
                            }
                        }

                        Repeater {
                            model: inspector.showPresets
                            delegate: RowLayout {
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: VLCStyle.margin_xxsmall

                                Widgets.ButtonExt {
                                    Layout.fillWidth: true
                                    text: modelData.name
                                    onClicked: inspector.applyShowPreset(modelData.name)
                                }

                                Widgets.IconToolButton {
                                    text: VLCIcons.remove
                                    description: qsTr("Delete preset")
                                    onClicked: inspector.deleteShowPreset(modelData.name)
                                }
                            }
                        }
                    }

                    // ================= TAB 1: AUDIO =================
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: VLCStyle.margin_small
                        visible: MainCtx.inspectorTab === 1

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Equalizer (10-Band)")
                                color: theme.fg.primary
                            }
                            Widgets.CheckBoxExt {
                                checked: inspector.equalizerEnabled
                                onToggled: inspector.equalizerEnabled = checked
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xxsmall

                            Repeater {
                                model: inspector.equalizerPresetNames
                                delegate: Widgets.ButtonExt {
                                    required property string modelData
                                    text: modelData
                                    checked: inspector.equalizerPreset === modelData
                                    onClicked: inspector.applyEqualizerPreset(modelData)
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Preamp")
                                color: theme.fg.primary
                            }
                            Widgets.CaptionLabel {
                                font.family: VLCStyle.fontFamilyMono
                                text: inspector.equalizerPreamp.toFixed(1) + " dB"
                                color: theme.fg.secondary
                            }
                        }

                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: -20
                            to: 20
                            stepSize: 0.5
                            value: inspector.equalizerPreamp
                            onMoved: inspector.equalizerPreamp = value
                        }

                        Repeater {
                            model: ["31 Hz", "63 Hz", "125 Hz", "250 Hz", "500 Hz", "1 kHz", "2 kHz", "4 kHz", "8 kHz", "16 kHz"]
                            delegate: RowLayout {
                                required property string modelData
                                required property int index
                                Layout.fillWidth: true
                                spacing: VLCStyle.margin_xsmall

                                Widgets.CaptionLabel {
                                    Layout.preferredWidth: VLCStyle.dp(50, VLCStyle.scale)
                                    font.family: VLCStyle.fontFamilyMono
                                    text: modelData
                                    color: theme.fg.secondary
                                }

                                Widgets.SliderExt {
                                    Layout.fillWidth: true
                                    from: -20
                                    to: 20
                                    stepSize: 0.5
                                    value: inspector.equalizerBands[index] ?? 0.0
                                    onMoved: inspector.setEqualizerBand(index, value)
                                }

                                Widgets.CaptionLabel {
                                    Layout.preferredWidth: VLCStyle.dp(46, VLCStyle.scale)
                                    horizontalAlignment: Text.AlignRight
                                    font.family: VLCStyle.fontFamilyMono
                                    text: (inspector.equalizerBands[index] ?? 0.0).toFixed(1)
                                    color: theme.fg.secondary
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Audio Delay")
                                color: theme.fg.primary
                            }
                            Widgets.CaptionLabel {
                                font.family: VLCStyle.fontFamilyMono
                                text: Player.audioDelayMS + " ms"
                                color: theme.fg.secondary
                            }
                        }

                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: -3000
                            to: 3000
                            stepSize: 50
                            value: Player.audioDelayMS
                            onMoved: Player.audioDelayMS = Math.round(value)
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Seekbar Waveform Overlay")
                                color: theme.fg.primary
                            }
                            Widgets.CheckBoxExt {
                                checked: MainCtx.showSeekWaveform
                                onToggled: MainCtx.showSeekWaveform = checked
                            }
                        }

                        Widgets.ButtonExt {
                            Layout.fillWidth: true
                            text: qsTr("Reset Audio & EQ")
                            onClicked: inspector.resetAudio()
                        }
                    }

                    // ================= TAB 2: VIDEO =================
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: VLCStyle.margin_small
                        visible: MainCtx.inspectorTab === 2

                        Widgets.MenuCaption {
                            text: qsTr("Color Presets")
                            color: theme.fg.secondary
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xxsmall
                            Repeater {
                                model: inspector.videoPresetNames
                                delegate: Widgets.ButtonExt {
                                    required property string modelData
                                    text: modelData
                                    checked: inspector.videoPreset === modelData
                                    onClicked: inspector.applyVideoPreset(modelData)
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Brightness"); color: theme.fg.primary }
                            Widgets.CaptionLabel { font.family: VLCStyle.fontFamilyMono; text: inspector.brightness.toFixed(2); color: theme.fg.secondary }
                        }
                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: 0.2; to: 2.0; stepSize: 0.02
                            value: inspector.brightness
                            onMoved: inspector.brightness = value
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Contrast"); color: theme.fg.primary }
                            Widgets.CaptionLabel { font.family: VLCStyle.fontFamilyMono; text: inspector.contrast.toFixed(2); color: theme.fg.secondary }
                        }
                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: 0.2; to: 2.0; stepSize: 0.02
                            value: inspector.contrast
                            onMoved: inspector.contrast = value
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Saturation"); color: theme.fg.primary }
                            Widgets.CaptionLabel { font.family: VLCStyle.fontFamilyMono; text: inspector.saturation.toFixed(2); color: theme.fg.secondary }
                        }
                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: 0.0; to: 2.5; stepSize: 0.05
                            value: inspector.saturation
                            onMoved: inspector.saturation = value
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Hue"); color: theme.fg.primary }
                            Widgets.CaptionLabel { font.family: VLCStyle.fontFamilyMono; text: Math.round(inspector.hue) + "°"; color: theme.fg.secondary }
                        }
                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: -180; to: 180; stepSize: 2
                            value: inspector.hue
                            onMoved: inspector.hue = value
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel { Layout.fillWidth: true; text: qsTr("Gamma"); color: theme.fg.primary }
                            Widgets.CaptionLabel { font.family: VLCStyle.fontFamilyMono; text: inspector.gamma.toFixed(2); color: theme.fg.secondary }
                        }
                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: 0.3; to: 3.0; stepSize: 0.02
                            value: inspector.gamma
                            onMoved: inspector.gamma = value
                        }

                        Widgets.MenuCaption {
                            text: qsTr("Transform & Orientation")
                            color: theme.fg.secondary
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xxsmall
                            Repeater {
                                model: [
                                    { label: qsTr("None"),   val: "" },
                                    { label: "90°",          val: "90" },
                                    { label: "180°",         val: "180" },
                                    { label: "270°",         val: "270" },
                                    { label: qsTr("H-Flip"), val: "hflip" },
                                    { label: qsTr("V-Flip"), val: "vflip" }
                                ]
                                delegate: Widgets.ButtonExt {
                                    required property var modelData
                                    text: modelData.label
                                    checked: inspector.transformType === modelData.val
                                    onClicked: inspector.transformType = modelData.val
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Technical Media Metadata HUD")
                                color: theme.fg.primary
                            }
                            Widgets.CheckBoxExt {
                                checked: MainCtx.showMediaMetadata
                                onToggled: MainCtx.showMediaMetadata = checked
                            }
                        }

                        Widgets.ButtonExt {
                            Layout.fillWidth: true
                            text: qsTr("Reset Video Adjustments")
                            onClicked: inspector.resetVideo()
                        }
                    }

                    // ================= TAB 3: PLAYBACK =================
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: VLCStyle.margin_small
                        visible: MainCtx.inspectorTab === 3

                        RowLayout {
                            Layout.fillWidth: true
                            Widgets.CaptionLabel {
                                Layout.fillWidth: true
                                text: qsTr("Playback Speed")
                                color: theme.fg.primary
                            }
                            Widgets.CaptionLabel {
                                font.family: VLCStyle.fontFamilyMono
                                text: Player.rate.toFixed(2) + "x"
                                color: theme.accent
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xxsmall
                            Repeater {
                                model: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                                delegate: Widgets.ButtonExt {
                                    required property real modelData
                                    text: modelData + "x"
                                    checked: Math.abs(Player.rate - modelData) < 0.02
                                    onClicked: Player.rate = modelData
                                }
                            }
                        }

                        Widgets.SliderExt {
                            Layout.fillWidth: true
                            from: 0.25
                            to: 4.0
                            stepSize: 0.05
                            value: Player.rate
                            onMoved: Player.rate = value
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: VLCStyle.dp(1, VLCStyle.scale)
                            color: theme.separator
                        }

                        Widgets.MenuCaption {
                            text: qsTr("Sleep Timer")
                            color: theme.fg.secondary
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xxsmall
                            Repeater {
                                model: [
                                    { label: qsTr("Off"), mins: 0 },
                                    { label: "15m",       mins: 15 },
                                    { label: "30m",       mins: 30 },
                                    { label: "60m",       mins: 60 },
                                    { label: "90m",       mins: 90 }
                                ]
                                delegate: Widgets.ButtonExt {
                                    required property var modelData
                                    text: modelData.label
                                    checked: inspector.sleepTimerMinutes === modelData.mins
                                    onClicked: inspector.setSleepTimer(modelData.mins)
                                }
                            }
                        }

                        Widgets.CaptionLabel {
                            visible: inspector.sleepTimerRemainingSec > 0
                            font.family: VLCStyle.fontFamilyMono
                            text: qsTr("Pauses in %1").arg(root._formatCountdown(inspector.sleepTimerRemainingSec))
                            color: theme.accent
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: VLCStyle.dp(1, VLCStyle.scale)
                            color: theme.separator
                        }

                        Widgets.MenuCaption {
                            text: qsTr("Quick Actions & A-B Loop")
                            color: theme.fg.secondary
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xsmall

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: {
                                    if (Player.ABloopState === Player.ABLOOP_STATE_A)
                                        return qsTr("Set Loop Point B")
                                    if (Player.ABloopState === Player.ABLOOP_STATE_B)
                                        return qsTr("Clear A-B Loop")
                                    return qsTr("A-B Loop")
                                }
                                checked: Player.ABloopState !== Player.ABLOOP_STATE_NONE
                                onClicked: Player.toggleABloopState()
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xsmall

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: qsTr("Prev Frame")
                                onClicked: Player.framePrev()
                            }

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: qsTr("Next Frame")
                                onClicked: Player.frameNext()
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: VLCStyle.margin_xsmall

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: qsTr("Snapshot")
                                onClicked: Player.snapshot()
                            }

                            Widgets.ButtonExt {
                                Layout.fillWidth: true
                                text: Player.recording ? qsTr("Stop Recording") : qsTr("Record")
                                iconTxt: VLCIcons.record
                                checked: Player.recording
                                onClicked: Player.toggleRecord()
                            }
                        }
                    }
                }
            }
        }
    }
}
