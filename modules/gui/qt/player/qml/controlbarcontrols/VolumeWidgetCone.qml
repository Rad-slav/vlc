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

import VLC.PlayerControls
import VLC.MainInterface
import VLC.Util
import VLC.Style
import VLC.Player
import VLC.Widgets as Widgets

VolumeWidget {
    id: root

    slider.implicitWidth: VLCStyle.dp(92, VLCStyle.scale)
    slider.opacity: 1.0
    slider.handle: Item {
        visible: false
        implicitWidth: 0
        implicitHeight: 0
    }
    tickMark.visible: false

    slider.background: Item {
        id: coneTrack

        x: root.slider.leftPadding
        y: root.slider.topPadding + root.slider.availableHeight / 2 - height / 2

        width: root.slider.availableWidth
        height: Math.max(VLCStyle.dp(20, VLCStyle.scale), root.button.height * 0.78)

        readonly property real volRatio: root.slider.position
        readonly property bool isMuted: root._player.muted
        readonly property color accentColor: root.slider.colorContext.accent
        readonly property color negColor: root.slider.colorContext.fg.negative
        readonly property color borderColor: root.slider.colorContext.border
        readonly property bool isDark: root.slider.colorContext.palette.isDark

        function sliceColor(ratio) {
            if (ratio > coneTrack.volRatio)
                return coneTrack.isDark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.12)
            if (coneTrack.isMuted)
                return coneTrack.isDark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.30)
            if (root._maxvol > 100 && ratio > root._fullvolpos)
                return coneTrack.negColor
            const blendEnd = Math.max(0.01, root._fullvolpos * 0.72)
            if (ratio < blendEnd) {
                const t = Math.max(0, Math.min(1, ratio / blendEnd))
                const r0 = 16 / 255.0
                const g0 = 185 / 255.0
                const b0 = 129 / 255.0
                const ac = coneTrack.accentColor
                return Qt.rgba(r0 + (ac.r - r0) * t, g0 + (ac.g - g0) * t, b0 + (ac.b - b0) * t, 1.0)
            }
            return coneTrack.accentColor
        }

        Widgets.AnimatedBackground {
            anchors.fill: parent
            anchors.margins: -VLCStyle.margin_xxxsmall
            visible: (border.color.a > 0.0)
            enabled: root.slider.colorContext.initialized
            color: "transparent"
            radius: VLCStyle.radius_small
            border.color: root.slider.visualFocus ? root.slider.colorContext.visualFocus
                                                  : Qt.alpha(root.slider.colorContext.visualFocus, 0.0)
        }

        Item {
            id: coneBody
            anchors.fill: parent
            anchors.topMargin: 2
            anchors.bottomMargin: 2

            readonly property real flangeW: Math.max(4, width * 0.10)
            readonly property real bodyW: Math.max(0, width - flangeW - 3)
            readonly property int sliceCount: 36

            Repeater {
                model: coneBody.sliceCount

                delegate: Rectangle {
                    required property int index

                    readonly property real ratio: index / Math.max(1, coneBody.sliceCount - 1)
                    readonly property real minH: Math.max(4, coneBody.height * 0.24)
                    readonly property real maxH: Math.max(minH, coneBody.height * 0.80)

                    x: 2 + (index * coneBody.bodyW / coneBody.sliceCount)
                    width: Math.max(1.5, (coneBody.bodyW / coneBody.sliceCount) + 0.6)
                    height: minH + (maxH - minH) * ratio
                    anchors.verticalCenter: parent.verticalCenter
                    radius: (index === 0) ? VLCStyle.dp(2, VLCStyle.scale) : 0
                    color: coneTrack.sliceColor(ratio)

                    Rectangle {
                        anchors.fill: parent
                        visible: (parent.ratio >= 0.34 && parent.ratio <= 0.44)
                              || (parent.ratio >= 0.58 && parent.ratio <= 0.68)
                        color: coneTrack.isDark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.55)
                    }
                }
            }

            Rectangle {
                x: 2 + coneBody.bodyW
                width: coneBody.flangeW
                height: coneBody.height
                anchors.verticalCenter: parent.verticalCenter
                radius: VLCStyle.dp(2, VLCStyle.scale)
                color: coneTrack.sliceColor(1.0)
                border.width: 1
                border.color: coneTrack.isDark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.22)
            }
        }
    }
}
