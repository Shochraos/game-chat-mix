import QtQuick
import qs.Modules.ControlCenter
import qs.Modules.Plugins
import "internal" as Mix

PluginComponent {
    id: root

    readonly property var mix: Mix.GameChatState
    readonly property real popoutScreenMargin: 24

    layerNamespacePlugin: "gamechat-mix"
    popoutWidth: Math.min(CcMetrics.sheetWidthFor(5), (parentScreen?.width ?? Infinity) - popoutScreenMargin)
    pillRightClickAction: () => mix.setMix(50)

    horizontalBarPill: Component {
        Mix.MixPill {
            mix: root.mix
            iconSize: root.iconSize
            onTriggered: root.triggerPopout()
        }
    }

    verticalBarPill: Component {
        Mix.MixPill {
            mix: root.mix
            iconSize: root.iconSize
            vertical: true
            onTriggered: root.triggerPopout()
        }
    }

    popoutContent: Component {
        Mix.MixPopout {
            mix: root.mix
        }
    }
}
