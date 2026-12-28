import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.ControlCenter

Item {
    id: root

    required property string iconName
    required property string title
    required property string subtitle
    required property bool available
    required property bool audible

    signal toggled

    implicitHeight: CcMetrics.tileHeight

    Rectangle {
        anchors.fill: parent
        radius: CcMetrics.tileRadius(width, height)
        color: CcMetrics.tileInactiveColor
        border.width: Theme.layerOutlineWidth
        border.color: Theme.outlineMedium
    }

    DActionButton {
        id: iconBox
        anchors.left: parent.left
        anchors.leftMargin: CcMetrics.tilePadding
        anchors.verticalCenter: parent.verticalCenter
        buttonSize: CcMetrics.touchTarget
        radius: root.audible && Theme.shapeMorph ? Math.min(CcMetrics.iconBoxActiveRadius, buttonSize / 2) : CcMetrics.pillRadius(buttonSize, buttonSize)
        backgroundColor: root.audible ? CcMetrics.tileActiveColor : CcMetrics.iconBoxInactiveColor
        border.width: Theme.layerOutlineWidth
        border.color: Theme.outlineMedium
        iconName: root.iconName
        iconSize: CcMetrics.iconBoxIconSize
        iconColor: root.audible ? CcMetrics.tileActiveContent : CcMetrics.tileInactiveContent
        iconFilled: root.audible
        enabled: root.available
        tooltipText: root.audible ? `Silence ${root.title}` : `Bring ${root.title} back`
        Accessible.description: `${root.title} ${root.subtitle}`
        onClicked: root.toggled()
    }

    Column {
        anchors.left: iconBox.right
        anchors.leftMargin: CcMetrics.tileTextGap
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingXXS

        StyledText {
            width: parent.width
            text: root.title
            font.pixelSize: CcMetrics.denseTileText ? Theme.fontSizeMedium : Theme.fontSizeLarge
            font.weight: Theme.fontWeightMedium
            color: root.available ? CcMetrics.tileInactiveContent : Theme.onSurface_38
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            wrapMode: Text.NoWrap
        }

        StyledText {
            width: parent.width
            text: root.subtitle
            font.pixelSize: CcMetrics.denseTileText ? Theme.fontSizeSmall : Theme.fontSizeMedium
            color: root.available ? CcMetrics.tileInactiveSubtitle : Theme.onSurface_38
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            wrapMode: Text.NoWrap
        }
    }
}
