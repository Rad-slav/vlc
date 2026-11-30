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

        onVolRatioChanged: coneCanvas.requestPaint()
        onIsMutedChanged: coneCanvas.requestPaint()
        onAccentColorChanged: coneCanvas.requestPaint()
        onBorderColorChanged: coneCanvas.requestPaint()
        onIsDarkChanged: coneCanvas.requestPaint()
        onWidthChanged: coneCanvas.requestPaint()
        onHeightChanged: coneCanvas.requestPaint()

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

        Canvas {
            id: coneCanvas

            anchors.fill: parent
            antialiasing: true

            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                if (width <= 4 || height <= 4)
                    return

                const padY = 2
                const tipX = 3
                const tipHalfH = Math.max(2.0, height * 0.14)
                const baseW = Math.max(4.0, width * 0.08)
                const bodyEndX = width - baseW - 2
                const midY = height / 2.0
                const topY = padY + 2
                const botY = height - padY - 2

                function traceConePath() {
                    ctx.beginPath()
                    // Sideways cone: rounded tip on left, flared base flange on right
                    ctx.moveTo(tipX, midY - tipHalfH)
                    ctx.lineTo(bodyEndX, topY)
                    ctx.lineTo(bodyEndX, padY)
                    ctx.lineTo(width - 2, padY)
                    ctx.lineTo(width - 2, height - padY)
                    ctx.lineTo(bodyEndX, height - padY)
                    ctx.lineTo(bodyEndX, botY)
                    ctx.lineTo(tipX, midY + tipHalfH)
                    ctx.closePath()
                }

                // 1. Cone track background
                ctx.save()
                traceConePath()
                ctx.fillStyle = coneTrack.isDark ? "rgba(255, 255, 255, 0.12)" : "rgba(0, 0, 0, 0.10)"
                ctx.fill()
                ctx.clip()

                // 2. Active gradient fill clipped to current volume position
                const fillW = Math.max(0, Math.min(width, width * coneTrack.volRatio))
                if (fillW > 0) {
                    ctx.save()
                    ctx.beginPath()
                    ctx.rect(0, 0, fillW, height)
                    ctx.clip()

                    if (coneTrack.isMuted) {
                        ctx.fillStyle = coneTrack.isDark ? "rgba(255, 255, 255, 0.28)" : "rgba(0, 0, 0, 0.28)"
                    } else {
                        const grad = ctx.createLinearGradient(0, 0, width, 0)
                        grad.addColorStop(0.0, "#10B981")
                        grad.addColorStop(Math.min(0.95, root._fullvolpos * 0.72), coneTrack.accentColor.toString())
                        if (root._maxvol > 100) {
                            grad.addColorStop(Math.min(0.98, root._fullvolpos), coneTrack.accentColor.toString())
                            grad.addColorStop(1.0, coneTrack.negColor.toString())
                        } else {
                            grad.addColorStop(1.0, coneTrack.accentColor.toString())
                        }
                        ctx.fillStyle = grad
                    }
                    ctx.fillRect(0, 0, fillW, height)
                    ctx.restore()
                }

                // 3. Signature reflective cone bands
                ctx.fillStyle = coneTrack.isDark ? "rgba(255, 255, 255, 0.28)" : "rgba(255, 255, 255, 0.55)"
                const s1 = width * 0.34
                const s2 = width * 0.58
                const sw = Math.max(3, width * 0.11)
                ctx.fillRect(s1, 0, sw, height)
                ctx.fillRect(s2, 0, sw, height)
                ctx.restore()

                // 4. Crisp outline
                ctx.save()
                traceConePath()
                ctx.lineWidth = 1.2
                ctx.strokeStyle = coneTrack.isDark ? "rgba(255, 255, 255, 0.28)" : "rgba(0, 0, 0, 0.26)"
                ctx.stroke()
                ctx.restore()
            }
        }
    }
}
