/*****************************************************************************
 * Copyright (C) 2019 VLC authors and VideoLAN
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
import QtQuick.Window


import VLC.MainInterface
import VLC.Player
import VLC.Style
import VLC.PlayerControls
import VLC.Playlist
import VLC.Widgets as Widgets
import VLC.Menus as Menus
import VLC.Util

FocusScope{
    id: root

    // Properties

    required property int textWidth

    // For now, used for d&d functionality
    // Not strictly necessary to set
    property Item plListView

    property int reservedHeight: 0

    property int topMargin: 0
    property int sideMargin: 0

    property string title

    property bool showCSD: false
    property bool showToolbar: false
    property bool pinControls: false

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    // Private

    property bool _showTopBar: (pinControls === false || showToolbar === false)

    property bool _showCenterText: (pinControls && showToolbar === false && showCSD)

    readonly property int _sideMargin: VLCStyle.margin_small + sideMargin

    // Aliases

    property bool resumeVisible: false

    property alias playlistVisible: playlistButton.checked

    // Signals

    signal togglePlaylistVisibility()
    signal requestLockUnlockAutoHide(bool lock)
    signal backRequested()

    ///incomming signal to request all menu and popup to close
    signal forceUnlock()

    // Settings

    Accessible.role: Accessible.ToolBar
    Accessible.name: qsTr("Player topbar")
    AccessibleCompat.id: "playerTopBar"

    // Events

    Component.onCompleted: _layout()

    onShowCSDChanged: _layout()
    onPinControlsChanged: _layout()
    onShowToolbarChanged: _layout()
    onTopMarginChanged: _layout()
    onSideMarginChanged: _layout()

    on_ShowTopBarChanged: _layout()
    on_ShowCenterTextChanged: _layout()

    // Functions

    // FIXME: Imperative layouting in QML is stupid, this needs to be gone.
    function _layoutLine(c1, c2, offset)
    {
        let c1Height = c1?.implicitHeight ?? 0
        let c2Height = c2?.implicitHeight ?? 0

        if (c2 === csdDecorations) {
            //csdDecorations.implicitHeight gets overwritten when the height is set,
            //VLCStyle.icon_normal is its initial value
            c2Height = VLCStyle.icon_normal
        }

        const lineHeight = Math.max(c1Height, c2Height)

        if (c1) {
            c1.height = lineHeight
            c1.anchors.topMargin = offset
        }

        if (c2) {
            c2.height = lineHeight
            c2.anchors.topMargin = offset
        }
        return lineHeight
    }

    // FIXME: Imperative layouting in QML is stupid, this needs to be gone.
    //FIXME: if CSD will be weirdly placed if application safe-area are used,
    //nota that if you need a safe area (kiosk mode), you probably don't need CSD
    function _layout() {
        let offset = topMargin

        if (_showCenterText) {
            //place everything on one line
            //csdDecorations.implicitHeight gets overwritten when the height is set,
            //VLCStyle.icon_normal is its initial value
            const lineHeight = Math.max(logoOrResume.implicitHeight, playlistGroup.implicitHeight, VLCStyle.icon_normal)

            centerTitleText.y = 0
            centerTitleText.height = lineHeight

            csdDecorations.height  = lineHeight

            logoOrResume.height =  lineHeight

            playlistGroup.height = lineHeight
            playlistGroup.anchors.topMargin = 0
            playlistGroup.extraRightMargin = Qt.binding(function() { return width - csdDecorations.x })


            implicitHeight = lineHeight
            offset += lineHeight

        } else {
            playlistGroup.extraRightMargin = 0

            let left = undefined
            let right = undefined
            let logoPlaced = false

            if (showToolbar) {
                left = menubar
            }

            if (showCSD) {
                right = csdDecorations
                if (!left) {
                    left = logoOrResume
                    logoPlaced = true
                }
            }

            if (!!left || !!right) {
                offset += _layoutLine(left, right, offset)

                if (showCSD) {
                    tapNDrag.height = offset
                }
            }

            if (!logoPlaced) {
                left = logoOrResume
            } else {
                left = undefined
            }

            if (_showTopBar)
                right = playlistGroup
            else
                right = undefined

            const barHeight = _layoutLine(left, right, offset)
            centerTitleText.y = offset
            centerTitleText.height = barHeight
            offset += barHeight
        }

        implicitHeight = offset
        reservedHeight = offset
    }

    // Children

    //drag and dbl click the titlebar in CSD mode
    Loader {
        id: tapNDrag

        anchors.fill: parent
        active: root.showCSD
        source: "qrc:///qt/qml/VLC/Widgets/CSDTitlebarTapNDrapHandler.qml"

        Connections {
            target: tapNDrag.item
            enabled: tapNDrag.status === Loader.Ready
            function onCsdMenuVisibleChanged() {
                root.requestLockUnlockAutoHide(tapNDrag.item.csdMenuVisible)
            }
        }
    }

    // Components -
    Menus.Menubar {
        id: menubar

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: root.sideMargin
        anchors.right: root.showCSD ? csdDecorations.left : parent.right


        visible: root.showToolbar
        enabled: root.showToolbar

        onHoveredChanged: menu => root.requestLockUnlockAutoHide(hovered)
        onMenuOpenedChanged: menu => root.requestLockUnlockAutoHide(menuOpened)
        onImplicitHeightChanged: root._layout()
    }

    Item {
        id: logoOrResume

        anchors.left: root.left
        anchors.top: root.top
        anchors.leftMargin: root._sideMargin

        implicitWidth: logoGroup.implicitWidth
        implicitHeight: _showTopBar ? logoGroup.implicitHeight : 0

        onImplicitHeightChanged: root._layout()

        Row {
            id: logoGroup

            anchors.verticalCenter: parent.verticalCenter
            spacing: VLCStyle.margin_xsmall

            visible: root._showTopBar

            readonly property string _folderName: {
                const rawUrl = Player.url ? Player.url.toString() : ""
                if (!rawUrl.startsWith("file://"))
                    return ""
                const lastSlash = rawUrl.lastIndexOf("/")
                if (lastSlash <= 7)
                    return ""
                const dirUrl = rawUrl.substring(0, lastSlash)
                const dirSlash = dirUrl.lastIndexOf("/")
                const name = dirSlash >= 0 ? dirUrl.substring(dirSlash + 1) : dirUrl
                try {
                    return decodeURIComponent(name)
                } catch (e) {
                    return name
                }
            }

            Widgets.IconToolButton {
                id: backBtn

                anchors.verticalCenter: parent.verticalCenter

                objectName: "IconToolButton"
                font.pixelSize: VLCStyle.icon_banner
                text: VLCIcons.back
                description: qsTr("Back")

                AccessibleCompat.id: "topBarBackButton"

                focus: true

                Navigation.parentItem: root
                Navigation.rightItem: compactLibBtn
                onClicked: root.backRequested()

                onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
            }

            Widgets.IconToolButton {
                id: compactLibBtn

                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: VLCStyle.icon_banner
                text: VLCIcons.panel_left
                description: qsTr("Toggle Compact Library")
                checked: MainCtx.compactLibraryOpen

                AccessibleCompat.id: "topBarCompactLibraryButton"

                Navigation.parentItem: root
                Navigation.leftItem: backBtn
                Navigation.rightItem: bookmarksButton

                onClicked: MainCtx.compactLibraryOpen = !MainCtx.compactLibraryOpen
                onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
            }

            Widgets.BannerCone {
                id: logo

                anchors.verticalCenter: parent.verticalCenter

                color: theme.accent
            }

            T.AbstractButton {
                id: folderChip

                anchors.verticalCenter: parent.verticalCenter
                visible: logoGroup._folderName.length > 0
                enabled: visible

                implicitWidth: folderChipRow.implicitWidth + VLCStyle.margin_small * 2
                implicitHeight: VLCStyle.dp(26, VLCStyle.scale)

                hoverEnabled: true
                onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
                onClicked: MainCtx.compactLibraryOpen = !MainCtx.compactLibraryOpen

                T.ToolTip.visible: hovered
                T.ToolTip.delay: VLCStyle.delayToolTipAppear
                T.ToolTip.text: qsTr("Open folder files in Compact Library (%1)").arg(logoGroup._folderName)

                background: Rectangle {
                    radius: VLCStyle.radius_small
                    color: folderChip.hovered ? theme.bg.secondary : theme.bg.secondary.alpha(0.65)
                    border.width: VLCStyle.dp(1, VLCStyle.scale)
                    border.color: folderChip.hovered ? theme.accent.alpha(0.6) : theme.border
                }

                contentItem: Row {
                    id: folderChipRow
                    anchors.centerIn: parent
                    spacing: VLCStyle.margin_xxsmall

                    Widgets.IconLabel {
                        anchors.verticalCenter: parent.verticalCenter
                        text: VLCIcons.ic_fluent_folder_open_24_regular
                        font.pixelSize: VLCStyle.icon_small
                        color: theme.fg.secondary
                    }

                    T.Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: logoGroup._folderName
                        font.family: VLCStyle.fontFamilyUI
                        font.pixelSize: VLCStyle.dp(12, VLCStyle.scale)
                        font.weight: Font.Medium
                        color: theme.fg.primary
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        width: Math.min(implicitWidth, VLCStyle.dp(150, VLCStyle.scale))
                    }
                }
            }
        }
    }

    //FIXME use the the right class
    T.Label {
        id: centerTitleText

        readonly property int _leftLimit: logoOrResume.x + logoOrResume.width
        readonly property int _rightLimit: playlistGroup.x
        readonly property int _availableWidth: _rightLimit - _leftLimit
        readonly property int _centerX: ((root.width - centerTitleText.implicitWidth) / 2)
        readonly property bool _alignHCenter: _centerX > _leftLimit
                                              && _centerX + centerTitleText.implicitWidth < _rightLimit

        readonly property bool _canFitCenter: _availableWidth > VLCStyle.dp(120, VLCStyle.scale)

        visible: ((_showCenterText || (!root.pinControls && _canFitCenter)) && root.resumeVisible === false)

        enabled: visible

        width: Math.min(centerTitleText._availableWidth, centerTitleText.implicitWidth)

        leftPadding: VLCStyle.margin_small
        rightPadding: VLCStyle.margin_small

        text: root.title
        color: theme.fg.primary
        font.family: VLCStyle.fontFamilyUI
        font.pixelSize: VLCStyle.dp(14, VLCStyle.scale)
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter

        on_AlignHCenterChanged: _layout()
        Component.onCompleted: _layout()

        function _layout() {
            if (_alignHCenter) {
                centerTitleText.x = 0
                centerTitleText.anchors.horizontalCenter = root.horizontalCenter
            } else {
                centerTitleText.anchors.horizontalCenter = undefined
                centerTitleText.x = Qt.binding(function() { return centerTitleText._leftLimit })
            }
        }
    }

    //FIXME use the the right class
    T.Label {
        id: leftTitleText

        anchors.left: parent.left
        anchors.top: logoOrResume.bottom
        anchors.leftMargin: root._sideMargin

        width: root.textWidth - VLCStyle.margin_normal

        visible: (!root.pinControls && !centerTitleText.visible)

        enabled: visible

        topPadding: VLCStyle.margin_large
        leftPadding: logo.x

        text: root.title
        horizontalAlignment: Text.AlignLeft
        color: theme.fg.primary
        font.family: VLCStyle.fontFamilyUI
        font.weight: Font.DemiBold
        font.pixelSize: VLCStyle.dp(18, VLCStyle.scale)
        elide: Text.ElideRight
    }

    Loader {
        id: csdDecorations

        anchors.top: parent.top
        anchors.right: parent.right

        focus: false
        height: VLCStyle.icon_normal
        active: root.showCSD
        enabled: root.showCSD
        visible: root.showCSD
        source:  VLCStyle.palette.hasCSDImage
            ? "qrc:///qt/qml/VLC/Widgets/CSDThemeButtonSet.qml"
            : "qrc:///qt/qml/VLC/Widgets/CSDWindowButtonSet.qml"

        Connections {
            target: csdDecorations.item
            enabled: csdDecorations.status === Loader.Ready
            function onButtonHoveredChanged() { root.requestLockUnlockAutoHide(csdDecorations.item.buttonHovered) }
        }
    }

    Row {
        id: playlistGroup

        property int extraRightMargin: 0

        focus: true
        spacing: VLCStyle.margin_xxsmall

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.rightMargin: root._sideMargin + extraRightMargin

        visible: root._showTopBar

        Widgets.IconToolButton {
            id: bookmarksButton

            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: VLCStyle.icon_banner
            width: VLCStyle.bannerButton_width
            height: VLCStyle.bannerButton_height

            text: VLCIcons.bookmark
            description: qsTr("Bookmarks & Chapters (Ctrl+B)")
            checked: MainCtx.bookmarksDrawerOpen
            AccessibleCompat.id: "topBarBookmarksButton"

            Navigation.parentItem: root
            Navigation.leftItem: compactLibBtn
            Navigation.rightItem: pipButton.visible ? pipButton : playlistButton

            onClicked: MainCtx.bookmarksDrawerOpen = !MainCtx.bookmarksDrawerOpen
            onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
        }

        Widgets.IconToolButton {
            id: pipButton

            anchors.verticalCenter: parent.verticalCenter
            visible: Player.hasVideoOutput && MainCtx.canShowVideoPIP
            enabled: visible
            font.pixelSize: VLCStyle.icon_banner
            width: VLCStyle.bannerButton_width
            height: VLCStyle.bannerButton_height

            text: VLCIcons.window_restore
            description: qsTr("Picture-in-Picture / Mini Player")
            AccessibleCompat.id: "topBarPipButton"

            Navigation.parentItem: root
            Navigation.leftItem: bookmarksButton
            Navigation.rightItem: playlistButton

            onClicked: MainCtx.playerView = false
            onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
        }

        PlaylistPane.PlaylistToggleButton {
            id: playlistButton

            anchors.verticalCenter: parent.verticalCenter
            objectName: ControlListModel.PLAYLIST_BUTTON
            font.pixelSize: VLCStyle.icon_banner
            text: VLCIcons.playlist
            description: qsTr("Play Queue")

            AccessibleCompat.id: "topBarPlayqueueButton"

            focus: root.showToolbar

            width: VLCStyle.bannerButton_width
            height: VLCStyle.bannerButton_height

            plListView: root.plListView

            Navigation.parentItem: root
            Navigation.leftItem: pipButton.visible ? pipButton : bookmarksButton
            Navigation.rightItem: fullscreenTopButton

            onClicked: togglePlaylistVisibility()

            Accessible.onToggleAction: togglePlaylistVisibility()

            onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
        }

        Widgets.IconToolButton {
            id: fullscreenTopButton

            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: VLCStyle.icon_banner
            width: VLCStyle.bannerButton_width
            height: VLCStyle.bannerButton_height

            text: (MainCtx.intfMainWindow.visibility === Window.FullScreen)
                  ? VLCIcons.defullscreen : VLCIcons.fullscreen
            description: qsTr("Toggle Fullscreen (F11)")
            AccessibleCompat.id: "topBarFullscreenButton"

            Navigation.parentItem: root
            Navigation.leftItem: playlistButton
            Navigation.rightItem: menuSelector

            onClicked: MainCtx.toggleInterfaceFullScreen()
            onHoveredChanged: root.requestLockUnlockAutoHide(hovered)
        }

        Widgets.IconToolButton {
            id: menuSelector

            anchors.verticalCenter: parent.verticalCenter
            visible: true
            enabled: visible
            focus: visible
            font.pixelSize: VLCStyle.icon_banner

            width: VLCStyle.bannerButton_width
            height: VLCStyle.bannerButton_height

            text: VLCIcons.more
            description: qsTr("Menu")

            AccessibleCompat.id: "topBarMenuButton"

            checked: Boolean(quickMenuPopup && quickMenuPopup.visible) || contextMenu.shown

            Navigation.parentItem: root
            Navigation.leftItem: fullscreenTopButton

            onClicked: {
                if (quickMenuPopup.visible)
                    quickMenuPopup.close()
                else
                    quickMenuPopup.open()
            }

            onHoveredChanged: root.requestLockUnlockAutoHide(hovered)

            T.Popup {
                id: quickMenuPopup

                parent: menuSelector
                x: menuSelector.width - width
                y: menuSelector.height + VLCStyle.margin_xxsmall
                width: VLCStyle.dp(248, VLCStyle.scale)
                implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                                         implicitContentHeight + topPadding + bottomPadding)
                padding: VLCStyle.margin_xsmall
                focus: true
                margins: MainCtx.windowExtendedMargin
                closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

                onOpened: root.requestLockUnlockAutoHide(true)
                onClosed: root.requestLockUnlockAutoHide(false)

                background: Rectangle {
                    radius: VLCStyle.radius_large
                    color: theme.bg.primary.alpha(0.96)
                    border.width: VLCStyle.dp(1, VLCStyle.scale)
                    border.color: theme.border
                }

                contentItem: Column {
                    spacing: VLCStyle.dp(2, VLCStyle.scale)

                    Widgets.CheckedDelegate {
                        width: parent.width
                        height: VLCStyle.dp(32, VLCStyle.scale)
                        text: qsTr("Hide Interface (Ctrl+H)")
                        checked: MainCtx.minimalView
                        font.family: VLCStyle.fontFamilyUI
                        font.pixelSize: VLCStyle.fontSize_normal
                        onClicked: {
                            MainCtx.minimalView = !MainCtx.minimalView
                            quickMenuPopup.close()
                        }
                    }

                    Widgets.CheckedDelegate {
                        width: parent.width
                        height: VLCStyle.dp(32, VLCStyle.scale)
                        text: qsTr("Player Inspector")
                        checked: MainCtx.inspectorOpen
                        font.family: VLCStyle.fontFamilyUI
                        font.pixelSize: VLCStyle.fontSize_normal
                        onClicked: {
                            MainCtx.inspectorOpen = !MainCtx.inspectorOpen
                            quickMenuPopup.close()
                        }
                    }

                    Widgets.CheckedDelegate {
                        width: parent.width
                        height: VLCStyle.dp(32, VLCStyle.scale)
                        text: qsTr("Bookmarks & Chapters")
                        checked: MainCtx.bookmarksDrawerOpen
                        font.family: VLCStyle.fontFamilyUI
                        font.pixelSize: VLCStyle.fontSize_normal
                        onClicked: {
                            MainCtx.bookmarksDrawerOpen = !MainCtx.bookmarksDrawerOpen
                            quickMenuPopup.close()
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: VLCStyle.dp(1, VLCStyle.scale)
                        color: theme.border
                    }

                    Widgets.ButtonExt {
                        width: parent.width
                        text: qsTr("Preferences...")
                        font.family: VLCStyle.fontFamilyUI
                        color: theme.fg.primary
                        onClicked: {
                            quickMenuPopup.close()
                            MainCtx.settingsOpen = true
                        }
                    }

                    Widgets.ButtonExt {
                        width: parent.width
                        text: qsTr("Full VLC Menu...")
                        font.family: VLCStyle.fontFamilyUI
                        color: theme.fg.secondary
                        onClicked: {
                            quickMenuPopup.close()
                            contextMenu.popup(menuSelector.mapToGlobal(0, menuSelector.height))
                        }
                    }
                }
            }

            Menus.QmlGlobalMenu {
                id: contextMenu

                ctx: MainCtx

                onAboutToShow: root.requestLockUnlockAutoHide(true)
                onAboutToHide: root.requestLockUnlockAutoHide(false)
            }

            Connections {
                target: root

                function onForceUnlock() {
                    if (quickMenuPopup && quickMenuPopup.visible)
                        quickMenuPopup.close()
                    contextMenu.close()
                }
            }
        }
    }
}
