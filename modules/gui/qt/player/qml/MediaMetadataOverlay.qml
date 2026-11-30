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
import VLC.Style
import VLC.Widgets as Widgets
import VLC.Util

Rectangle {
    id: root

    property var techInfo: ({})

    implicitWidth: Math.min(VLCStyle.dp(340, VLCStyle.scale),
                            infoCol.implicitWidth + VLCStyle.margin_large * 2)
    implicitHeight: infoCol.implicitHeight + VLCStyle.margin_normal * 2

    radius: VLCStyle.radius_large
    color: theme.bg.primary.alpha(0.86)
    border.width: VLCStyle.dp(1, VLCStyle.scale)
    border.color: theme.border

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    function refresh() {
        techInfo = MainCtx.inspectorController.mediaTechnicalInfo()
    }

    onVisibleChanged: {
        if (visible)
            refresh()
    }

    Connections {
        target: Player
        function onUrlChanged() { if (root.visible) root.refresh() }
        function onRateChanged() { if (root.visible) root.refresh() }
        function onPlayingStateChanged() { if (root.visible) root.refresh() }
    }

    ColumnLayout {
        id: infoCol
        anchors.fill: parent
        anchors.margins: VLCStyle.margin_normal
        spacing: VLCStyle.dp(4, VLCStyle.scale)

        RowLayout {
            Layout.fillWidth: true
            spacing: VLCStyle.margin_xsmall

            T.Label {
                Layout.fillWidth: true
                text: qsTr("MEDIA METADATA")
                font.family: VLCStyle.fontFamilyMono
                font.pixelSize: VLCStyle.dp(10, VLCStyle.scale)
                font.weight: Font.Bold
                color: theme.accent
            }

            Widgets.IconToolButton {
                text: VLCIcons.close
                font.pixelSize: VLCStyle.icon_small
                description: qsTr("Hide Metadata HUD")
                onClicked: MainCtx.showMediaMetadata = false
            }
        }

        T.Label {
            Layout.fillWidth: true
            text: root.techInfo.title ?? ""
            font.family: VLCStyle.fontFamilyUI
            font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
            font.weight: Font.DemiBold
            color: theme.fg.primary
            elide: Text.ElideRight
        }

        T.Label {
            Layout.fillWidth: true
            text: qsTr("%1  |  %2  |  Speed %3")
                  .arg(root.techInfo.container ?? "")
                  .arg(root.techInfo.sizeText ?? "")
                  .arg(root.techInfo.speed ?? "1.00x")
            font.family: VLCStyle.fontFamilyMono
            font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
            color: theme.fg.secondary
        }

        T.Label {
            Layout.fillWidth: true
            text: qsTr("Tracks — V:%1  A:%2  S:%3")
                  .arg(root.techInfo.videoTracks ?? 0)
                  .arg(root.techInfo.audioTracks ?? 0)
                  .arg(root.techInfo.subtitleTracks ?? 0)
            font.family: VLCStyle.fontFamilyMono
            font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
            color: theme.fg.secondary
        }
    }
}
