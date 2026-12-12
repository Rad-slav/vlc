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

    implicitWidth: VLCStyle.dp(340, VLCStyle.scale)

    property int activeTab: Player.hasChapters ? 0 : 1 // 0 = Chapters, 1 = Bookmarks

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    Connections {
        target: Player
        function onUrlChanged() {
            MainCtx.inspectorController.refreshBookmarksForUrl(Player.url)
        }
    }

    Component.onCompleted: {
        MainCtx.inspectorController.refreshBookmarksForUrl(Player.url)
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
                    text: qsTr("Chapters & Bookmarks")
                    font.family: VLCStyle.fontFamilyUI
                    font.pixelSize: VLCStyle.fontSize_xlarge
                    font.weight: Font.DemiBold
                    color: theme.fg.primary
                }

                Widgets.IconToolButton {
                    text: VLCIcons.settings
                    description: qsTr("Classic VLC Bookmarks Manager")
                    onClicked: DialogsProvider.bookmarksDialog()
                }

                Widgets.IconToolButton {
                    text: VLCIcons.close
                    description: qsTr("Close Drawer")
                    onClicked: MainCtx.bookmarksDrawerOpen = false
                }
            }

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
                        model: [qsTr("Chapters"), qsTr("Bookmarks")]
                        delegate: T.AbstractButton {
                            required property string modelData
                            required property int index

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            hoverEnabled: true
                            onClicked: root.activeTab = index

                            readonly property bool active: root.activeTab === index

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
                                font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                                font.weight: active ? Font.DemiBold : Font.Medium
                                color: active ? "#FFFFFF" : theme.fg.primary
                            }
                        }
                    }
                }
            }

            // Tab 0: Chapters
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.activeTab === 0
                clip: true
                model: Player.chapters
                spacing: VLCStyle.dp(4, VLCStyle.scale)
                T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                delegate: T.AbstractButton {
                    readonly property bool isCurrentChapter: Boolean(model.checked)
                    readonly property string chapterTitle: model.display ?? ""
                    readonly property var chapterTime: model.time

                    width: ListView.view.width - VLCStyle.dp(6, VLCStyle.scale)
                    height: VLCStyle.dp(36, VLCStyle.scale)
                    leftPadding: VLCStyle.margin_small
                    rightPadding: VLCStyle.margin_small
                    topPadding: 0
                    bottomPadding: 0
                    hoverEnabled: true
                    onClicked: Player.chapters.selectChapter(index)

                    background: Rectangle {
                        radius: VLCStyle.radius_normal
                        color: isCurrentChapter ? theme.accent.alpha(0.16)
                                                : (parent.hovered ? theme.bg.secondary : "transparent")
                        border.width: isCurrentChapter ? VLCStyle.dp(1, VLCStyle.scale) : 0
                        border.color: theme.accent
                    }

                    contentItem: RowLayout {
                        spacing: VLCStyle.margin_xsmall

                        T.Label {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            text: chapterTitle
                            elide: Text.ElideRight
                            font.family: VLCStyle.fontFamilyUI
                            font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                            font.weight: isCurrentChapter ? Font.DemiBold : Font.Normal
                            color: isCurrentChapter ? theme.accent : theme.fg.primary
                        }

                        T.Label {
                            Layout.alignment: Qt.AlignVCenter
                            text: chapterTime ? chapterTime.formatHMS() : ""
                            font.family: VLCStyle.fontFamilyMono
                            font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
                            color: theme.fg.secondary
                        }
                    }
                }

                Widgets.EmptyLabel {
                    anchors.centerIn: parent
                    width: parent.width - VLCStyle.margin_large
                    visible: parent.count === 0
                    text: qsTr("No chapters embedded in this media.")
                }
            }

            // Tab 1: Bookmarks
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.activeTab === 1
                spacing: VLCStyle.margin_xsmall

                RowLayout {
                    Layout.fillWidth: true
                    spacing: VLCStyle.margin_xsmall

                    Widgets.TextFieldExt {
                        id: bookmarkLabelInput
                        Layout.fillWidth: true
                        placeholderText: qsTr("Bookmark note...")
                    }

                    Widgets.ActionButtonPrimary {
                        text: qsTr("+ Add")
                        enabled: Player.isStarted
                        onClicked: {
                            MainCtx.inspectorController.addQuickBookmark(Player.url, bookmarkLabelInput.text)
                            bookmarkLabelInput.clear()
                        }
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: MainCtx.inspectorController.bookmarks
                    spacing: VLCStyle.dp(4, VLCStyle.scale)
                    T.ScrollBar.vertical: Widgets.ScrollBarExt {}

                    delegate: T.AbstractButton {
                        required property var modelData

                        width: ListView.view.width - VLCStyle.dp(6, VLCStyle.scale)
                        height: VLCStyle.dp(40, VLCStyle.scale)
                        leftPadding: VLCStyle.margin_small
                        rightPadding: VLCStyle.margin_xxsmall
                        topPadding: 0
                        bottomPadding: 0
                        hoverEnabled: true
                        onClicked: MainCtx.inspectorController.seekToMs(modelData.timeMs)

                        background: Rectangle {
                            radius: VLCStyle.radius_normal
                            color: parent.hovered ? theme.bg.secondary : theme.bg.secondary.alpha(0.5)
                        }

                        contentItem: RowLayout {
                            spacing: VLCStyle.margin_xsmall

                            T.Label {
                                Layout.alignment: Qt.AlignVCenter
                                text: modelData.timeText
                                font.family: VLCStyle.fontFamilyMono
                                font.pixelSize: VLCStyle.dp(11, VLCStyle.scale)
                                color: theme.accent
                            }

                            T.Label {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                text: modelData.label
                                elide: Text.ElideRight
                                font.family: VLCStyle.fontFamilyUI
                                font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                                color: theme.fg.primary
                            }

                            Widgets.IconToolButton {
                                Layout.alignment: Qt.AlignVCenter
                                text: VLCIcons.remove
                                description: qsTr("Remove bookmark")
                                onClicked: MainCtx.inspectorController.removeQuickBookmark(Player.url, modelData.id)
                            }
                        }
                    }

                    Widgets.EmptyLabel {
                        anchors.centerIn: parent
                        width: parent.width - VLCStyle.margin_large
                        visible: parent.count === 0
                        text: qsTr("No bookmarks yet. Click + Add to save a timestamp.")
                    }
                }
            }
        }
    }
}
