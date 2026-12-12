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
import VLC.Playlist
import VLC.Dialogs
import VLC.Style
import VLC.Widgets as Widgets
import VLC.Util

FocusScope {
    id: root

    implicitWidth: VLCStyle.dp(320, VLCStyle.scale)

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    Connections {
        target: Player
        function onUrlChanged() {
            if (MainCtx.compactLibraryOpen)
                MainCtx.inspectorController.refreshSiblingFiles(Player.url)
        }
    }

    Connections {
        target: MainCtx
        function onCompactLibraryOpenChanged() {
            if (MainCtx.compactLibraryOpen)
                MainCtx.inspectorController.refreshSiblingFiles(Player.url)
        }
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

            RowLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xsmall

                Widgets.SubtitleLabel {
                    Layout.fillWidth: true
                    text: qsTr("Compact Library")
                    font.family: VLCStyle.fontFamilyUI
                    font.pixelSize: VLCStyle.fontSize_xlarge
                    font.weight: Font.DemiBold
                    color: theme.fg.primary
                }

                Widgets.IconToolButton {
                    text: VLCIcons.ic_fluent_folder_open_24_regular
                    description: qsTr("Reveal Folder in File Manager")
                    onClicked: MainCtx.inspectorController.openContainingFolder(Player.url)
                }

                Widgets.IconToolButton {
                    text: VLCIcons.close
                    description: qsTr("Close Compact Library")
                    onClicked: MainCtx.compactLibraryOpen = false
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: VLCStyle.margin_xsmall

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    text: qsTr("Open File...")
                    onClicked: DialogsProvider.simpleOpenDialog()
                }

                Widgets.ButtonExt {
                    Layout.fillWidth: true
                    text: qsTr("Open Folder...")
                    onClicked: DialogsProvider.PLOpenDir()
                }
            }

            Widgets.MenuCaption {
                text: qsTr("Up Next & Folder Files")
                color: theme.fg.secondary
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: MainCtx.inspectorController.siblingFiles
                spacing: VLCStyle.dp(4, VLCStyle.scale)
                T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                delegate: T.AbstractButton {
                    required property var modelData

                    width: ListView.view.width - VLCStyle.dp(6, VLCStyle.scale)
                    height: VLCStyle.dp(42, VLCStyle.scale)
                    leftPadding: VLCStyle.margin_small
                    rightPadding: VLCStyle.margin_small
                    topPadding: 0
                    bottomPadding: 0
                    hoverEnabled: true
                    onClicked: MainPlaylistController.append([modelData.url], true)

                    background: Rectangle {
                        radius: VLCStyle.radius_normal
                        color: modelData.isCurrent
                               ? theme.accent.alpha(0.16)
                               : (parent.hovered ? theme.bg.secondary : "transparent")
                        border.width: modelData.isCurrent ? VLCStyle.dp(1, VLCStyle.scale) : 0
                        border.color: theme.accent
                    }

                    contentItem: RowLayout {
                        spacing: VLCStyle.margin_xsmall

                        T.Label {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            text: modelData.name
                            elide: Text.ElideMiddle
                            font.family: VLCStyle.fontFamilyUI
                            font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                            font.weight: modelData.isCurrent ? Font.DemiBold : Font.Normal
                            color: modelData.isCurrent ? theme.accent : theme.fg.primary
                        }

                        T.Label {
                            Layout.alignment: Qt.AlignVCenter
                            text: modelData.sizeText
                            font.family: VLCStyle.fontFamilyMono
                            font.pixelSize: VLCStyle.dp(10, VLCStyle.scale)
                            color: theme.fg.secondary
                        }
                    }
                }

                Widgets.EmptyLabel {
                    anchors.centerIn: parent
                    width: parent.width - VLCStyle.margin_large
                    visible: parent.count === 0
                    text: qsTr("Play a local file to browse sibling files in its folder.")
                }
            }
        }
    }
}
