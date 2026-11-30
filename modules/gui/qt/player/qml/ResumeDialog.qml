/*****************************************************************************
 * Copyright (C) 2020 VLC authors and VideoLAN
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

FocusScope {
    id: resumePanel

    property int maxWidth: VLCStyle.dp(560, VLCStyle.scale)

    implicitHeight: cardContainer.implicitHeight
    implicitWidth: cardContainer.implicitWidth

    baselineOffset: label.baselineOffset

    visible: false
    enabled: visible

    Accessible.role: Accessible.Dialog
    Accessible.name: qsTr("Resume dialog")

    signal hidden()

    function showResumePanel ()
    {
        resumePanel.visible = true
        countdownBar.width = Qt.binding(() => cardContainer.width)
        countdownAnim.restart()
        continueBtn.forceActiveFocus()
        resumeTimeout.start()
    }

    function hideResumePanel() {
        resumeTimeout.stop()
        countdownAnim.stop()
        resumePanel.visible = false
        Player.acknowledgeRestoreCallback()
        hidden()
    }

    Timer {
        id: resumeTimeout
        interval: 8000
        onTriggered: {
            countdownAnim.stop()
            resumePanel.visible = false
            hidden()
        }
    }

    Connections {
        target: Player
        function onCanRestorePlaybackChanged() {
            if (Player.canRestorePlayback) {
                showResumePanel()
            } else {
                hideResumePanel()
            }
        }
    }

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }


    Component.onCompleted: {
        if (Player.canRestorePlayback) {
            showResumePanel()
        }
    }

    Navigation.cancelAction: function() {
        hideResumePanel()
    }

    Rectangle {
        id: cardContainer

        readonly property int _targetWidth: Math.max(VLCStyle.dp(320, VLCStyle.scale),
                                                      Math.min(resumePanel.maxWidth > 0 ? resumePanel.maxWidth : VLCStyle.dp(560, VLCStyle.scale),
                                                               cardLayout.implicitWidth + VLCStyle.margin_large * 2))

        implicitWidth: _targetWidth
        implicitHeight: cardLayout.implicitHeight + VLCStyle.margin_small * 2
        width: implicitWidth
        height: implicitHeight

        radius: VLCStyle.radius_large
        color: theme.bg.primary.alpha(0.94)
        border.width: VLCStyle.dp(1, VLCStyle.scale)
        border.color: theme.border
        clip: true

        Flow {
            id: cardLayout

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: VLCStyle.margin_large
            anchors.rightMargin: VLCStyle.margin_large

            spacing: VLCStyle.margin_small

            T.Label {
                id: label

                color: theme.fg.primary
                font.family: VLCStyle.fontFamilyUI
                font.pixelSize: VLCStyle.fontSize_normal
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                height: Math.max(implicitHeight, continueBtn.implicitHeight)
                verticalAlignment: Text.AlignVCenter
                width: Math.min(implicitWidth,
                                Math.max(VLCStyle.dp(180, VLCStyle.scale),
                                         cardContainer._targetWidth - VLCStyle.margin_large * 2))

                text: qsTr("Do you want to restart the playback where you left off?")
            }

            Row {
                spacing: VLCStyle.margin_xsmall

                Widgets.ActionButtonPrimary {
                    id: continueBtn

                    text: qsTr("Continue")

                    AccessibleCompat.id: "resumeContinueButton"

                    font.family: VLCStyle.fontFamilyUI
                    font.weight: Font.DemiBold
                    focus: true
                    onClicked: {
                        Player.restorePlaybackPos()
                        hideResumePanel()
                    }

                    Navigation.parentItem: resumePanel
                    Navigation.rightItem: closeBtn
                    Keys.priority: Keys.AfterItem
                    Keys.onPressed: (event) => continueBtn.Navigation.defaultKeyAction(event)
                }

                Widgets.ButtonExt {
                    id: closeBtn

                    text: qsTr("Dismiss")

                    AccessibleCompat.id: "resumeDismissButton"

                    font.family: VLCStyle.fontFamilyUI
                    font.weight: Font.Medium
                    color: theme.fg.secondary
                    onClicked: hideResumePanel()

                    Navigation.parentItem: resumePanel
                    Navigation.leftItem: continueBtn
                    Keys.priority: Keys.AfterItem
                    Keys.onPressed: (event) => closeBtn.Navigation.defaultKeyAction(event)
                }
            }
        }

        Rectangle {
            id: countdownTrack

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: VLCStyle.dp(2, VLCStyle.scale)
            color: theme.fg.secondary.alpha(0.15)

            Rectangle {
                id: countdownBar

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: cardContainer.width
                color: theme.accent

                NumberAnimation {
                    id: countdownAnim
                    target: countdownBar
                    property: "width"
                    from: cardContainer.width
                    to: 0
                    duration: 8000
                }
            }
        }
    }
}
