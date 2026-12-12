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
import QtQuick.Templates as T
import QtQuick.Layouts

import VLC.MainInterface
import VLC.Widgets as Widgets
import VLC.Style
import VLC.Player
import VLC.Dialogs
import VLC.Util

Widgets.IconToolButton {
    id: root

    signal requestLockUnlockAutoHide(bool lock)
    signal menuOpened(var menu)

    text: VLCIcons.volume_medium
    description: qsTr("Audio & Tracks")
    AccessibleCompat.id: "audioTrackButton"

    checked: Boolean(popup && popup.visible)

    onClicked: {
        if (paintOnly || !popup)
            return
        if (popup.visible)
            popup.close()
        else
            popup.open()
    }

    function forceUnlock() {
        if (popup && popup.visible)
            popup.close()
    }

    T.Popup {
        id: popup

        property int activeTab: 0 // 0 = Audio, 1 = Video Tracks

        width: VLCStyle.dp(296, VLCStyle.scale)
        implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                                 implicitContentHeight + topPadding + bottomPadding)
        x: Math.round(root.width - width)
        y: -height - VLCStyle.margin_xsmall
        padding: VLCStyle.margin_small
        focus: true
        margins: MainCtx.windowExtendedMargin
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

        onOpened: {
            root.requestLockUnlockAutoHide(true)
            root.menuOpened(popup)
        }

        onClosed: {
            root.requestLockUnlockAutoHide(false)
            root.menuOpened(null)
        }

        readonly property ColorContext colorContext: ColorContext {
            id: popupTheme
            colorSet: ColorContext.Window
        }

        background: Rectangle {
            color: popupTheme.bg.primary.alpha(popupTheme.palette.isDark ? 0.94 : 0.98)
            radius: VLCStyle.radius_normal
            border.width: VLCStyle.border
            border.color: popupTheme.border
        }

        contentItem: ColumnLayout {
            spacing: VLCStyle.margin_xsmall

            RowLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xxsmall

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    text: qsTr("Audio")
                    checked: popup.activeTab === 0
                    onClicked: popup.activeTab = 0
                }

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    text: qsTr("Video Tracks")
                    checked: popup.activeTab === 1
                    onClicked: popup.activeTab = 1
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.border
                color: popupTheme.separator
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xxsmall
                visible: popup.activeTab === 0

                Widgets.MenuCaption {
                    text: qsTr("Audio Tracks")
                    color: popupTheme.fg.secondary
                }

                ListView {
                    id: audioTracksList
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, VLCStyle.dp(120, VLCStyle.scale))
                    clip: true
                    model: Player.audioTracks
                    spacing: VLCStyle.margin_xxxsmall

                    delegate: Widgets.CheckedDelegate {
                        readonly property bool isModelChecked: model.checked
                        width: audioTracksList.width
                        height: VLCStyle.dp(30, VLCStyle.scale)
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

                Widgets.MenuCaption {
                    Layout.topMargin: VLCStyle.margin_xxsmall
                    text: qsTr("Output Device")
                    color: popupTheme.fg.secondary
                }

                ListView {
                    id: audioDevicesList
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, VLCStyle.dp(110, VLCStyle.scale))
                    clip: true
                    model: Player.audioDevices
                    spacing: VLCStyle.margin_xxxsmall

                    delegate: Widgets.CheckedDelegate {
                        readonly property bool isModelChecked: model.checked
                        width: audioDevicesList.width
                        height: VLCStyle.dp(30, VLCStyle.scale)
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

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    Layout.topMargin: VLCStyle.margin_xxsmall
                    text: qsTr("Equalizer & Audio Sync...")
                    onClicked: {
                        popup.close()
                        MainCtx.openInspector(1)
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xxsmall
                visible: popup.activeTab === 1

                ListView {
                    id: videoTracksList
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, VLCStyle.dp(150, VLCStyle.scale))
                    clip: true
                    model: Player.videoTracks
                    spacing: VLCStyle.margin_xxxsmall

                    delegate: Widgets.CheckedDelegate {
                        readonly property bool isModelChecked: model.checked
                        width: videoTracksList.width
                        height: VLCStyle.dp(30, VLCStyle.scale)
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

                T.Label {
                    Layout.fillWidth: true
                    visible: videoTracksList.count === 0
                    text: qsTr("No video tracks available")
                    color: popupTheme.fg.secondary
                    font.family: VLCStyle.fontFamilyUI
                    font.pixelSize: VLCStyle.fontSize_normal
                    horizontalAlignment: Text.AlignHCenter
                    padding: VLCStyle.margin_xsmall
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: VLCStyle.margin_xxsmall

                    Widgets.ButtonExt {
                        Layout.fillWidth: true
                        iconTxt: VLCIcons.add
                        text: qsTr("Add track...")
                        onClicked: {
                            popup.close()
                            DialogsProvider.loadVideoFile()
                        }
                    }

                    Widgets.ButtonExt {
                        Layout.fillWidth: true
                        text: qsTr("Video Filters...")
                        onClicked: {
                            popup.close()
                            MainCtx.openInspector(2)
                        }
                    }
                }
            }
        }
    }
}
