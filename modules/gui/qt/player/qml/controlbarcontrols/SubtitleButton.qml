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

    text: VLCIcons.audiosub
    description: qsTr("Subtitles")
    AccessibleCompat.id: "subtitleButton"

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

        width: VLCStyle.dp(276, VLCStyle.scale)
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

                Widgets.SubtitleLabel {
                    Layout.fillWidth: true
                    text: qsTr("Subtitles")
                    font.family: VLCStyle.fontFamilyUI
                    font.pixelSize: VLCStyle.fontSize_large
                    color: popupTheme.fg.primary
                }

                Widgets.IconToolButton {
                    text: VLCIcons.effect_filter
                    description: qsTr("Subtitle settings & presets")
                    onClicked: {
                        popup.close()
                        MainCtx.openInspector(0)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.border
                color: popupTheme.separator
            }

            ListView {
                id: tracksList
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, VLCStyle.dp(180, VLCStyle.scale))
                clip: true
                model: Player.subtitleTracks
                spacing: VLCStyle.margin_xxxsmall

                delegate: Widgets.CheckedDelegate {
                    readonly property bool isModelChecked: model.checked
                    width: tracksList.width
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

            T.Label {
                Layout.fillWidth: true
                visible: tracksList.count === 0
                text: qsTr("No subtitle tracks loaded")
                color: popupTheme.fg.secondary
                font.family: VLCStyle.fontFamilyUI
                font.pixelSize: VLCStyle.fontSize_normal
                horizontalAlignment: Text.AlignHCenter
                padding: VLCStyle.margin_xsmall
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: VLCStyle.border
                color: popupTheme.separator
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xxsmall

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    iconTxt: VLCIcons.add
                    text: qsTr("Add file...")
                    onClicked: {
                        popup.close()
                        DialogsProvider.loadSubtitlesFile()
                    }
                }

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    iconTxt: VLCIcons.ic_fluent_arrow_download_24_regular
                    text: qsTr("Search online")
                    onClicked: {
                        popup.close()
                        Player.openVLsub()
                    }
                }
            }

            Widgets.ButtonExt {
                Layout.fillWidth: true
                text: qsTr("Timing, Font & Show Presets...")
                onClicked: {
                    popup.close()
                    MainCtx.openInspector(0)
                }
            }
        }
    }
}
