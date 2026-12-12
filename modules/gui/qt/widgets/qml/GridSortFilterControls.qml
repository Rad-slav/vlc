import QtQuick

import VLC.MainInterface
import VLC.Style
import VLC.Util
import VLC.Menus

NavigableRow {
    id: root

    spacing: VLCStyle.margin_normal
    enabled: gridListSegment.visible || sortControl.visible || searchBox.visible

    property SortMenu sortMenu: null
    required property SortCtx sort
    required property SearchCtx search

    readonly property ColorContext colorContext: ColorContext {
        id: theme
        colorSet: ColorContext.Window
    }

    Rectangle {
        id: gridListSegment

        visible: MainCtx.hasGridListMode
        enabled: visible
        height: VLCStyle.bannerButton_height
        width: segmentRow.implicitWidth + VLCStyle.dp(4, VLCStyle.scale)
        radius: VLCStyle.radius_normal
        color: theme.bg.secondary
        border.width: VLCStyle.dp(1, VLCStyle.scale)
        border.color: theme.border

        Row {
            id: segmentRow
            anchors.centerIn: parent
            spacing: VLCStyle.dp(2, VLCStyle.scale)

            IconToolButton {
                id: gridModeBtn
                width: VLCStyle.dp(28, VLCStyle.scale)
                height: VLCStyle.dp(26, VLCStyle.scale)
                font.pixelSize: VLCStyle.icon_small
                text: VLCIcons.grid
                checked: MainCtx.gridView
                description: qsTr("Grid View")
                onClicked: MainCtx.gridView = true
            }

            IconToolButton {
                id: listModeBtn
                width: VLCStyle.dp(28, VLCStyle.scale)
                height: VLCStyle.dp(26, VLCStyle.scale)
                font.pixelSize: VLCStyle.icon_small
                text: VLCIcons.list
                checked: !MainCtx.gridView
                description: qsTr("List View")
                onClicked: MainCtx.gridView = false
            }
        }
    }

    SortControl {
        id: sortControl

        visible: root.sort.available
        enabled: visible
        width: VLCStyle.bannerButton_width
        height: VLCStyle.bannerButton_height
        font.pixelSize: VLCStyle.icon_banner
        description: qsTr("Sort")

        model: root.sort.model

        menu: root.sortMenu

        sortKey:  root.sort.criteria
        sortOrder: root.sort.order

        onSortSelected: (key) => {
            root.sort.criteria = key
        }
        onSortOrderSelected: (type) => {
            root.sort.order = type
        }
    }

    SearchBox {
        id: searchBox

        //TODO: initialise visible value with MainCtx
        visible: root.search.available
        height: VLCStyle.bannerButton_height
        buttonWidth: VLCStyle.bannerButton_width

        Binding {
            target: root.search
            property: "pattern"
            value: searchBox.searchPattern
        }

        Connections {
            target: root.search
            function onAskShow() {
                searchBox.expandAndFocus()
            }
        }
    }
}
