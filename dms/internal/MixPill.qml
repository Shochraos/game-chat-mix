import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Widgets

Item {
    id: root

    required property var mix
    required property real iconSize
    property bool vertical: false

    signal triggered

    LayoutMirroring.enabled: I18n.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: contents.implicitWidth
    implicitHeight: contents.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Game / Chat Mix"
    Accessible.description: `Game ${mix.gameText}, Chat ${mix.chatText}`
    Accessible.onPressAction: triggered()
    Keys.onSpacePressed: triggered()
    Keys.onReturnPressed: triggered()
    Keys.onEnterPressed: triggered()

    Grid {
        id: contents
        anchors.centerIn: parent
        columns: root.vertical ? 1 : 3
        spacing: Theme.spacingXS + Theme.spacingXXS
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        opacity: root.mix.ready ? 1 : 0.4

        DIcon {
            name: "sports_esports"
            size: root.iconSize
            color: Theme.widgetIconColor
        }

        MixMeter {
            ratio: root.mix.ready ? root.mix.clampPercent(root.mix.gamePercent) / 100 : 0.5
            iconSize: root.iconSize
            vertical: root.vertical
        }

        DIcon {
            name: "headset_mic"
            size: root.iconSize
            color: Theme.widgetIconColor
        }
    }

    FocusRing {
        radius: Theme.cornerRadiusS
        visible: root.activeFocus
    }
}
