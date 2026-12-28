import QtQuick
import qs.Common
import qs.Services
import qs.Modules.ControlCenter
import qs.Modules.ControlCenter.Widgets
import qs.Modules.Plugins

PopoutComponent {
    id: root

    required property var mix

    LayoutMirroring.enabled: I18n.isRtl
    LayoutMirroring.childrenInherit: true
    spacing: CcMetrics.gridGap

    function focusFirstControl() {
        if (balance.visible && balance.sliderEnabled)
            balance.slider.forceActiveFocus(Qt.OtherFocusReason);
        else if (issueRow.visible)
            issueRow.focusAction();
    }

    onVisibleChanged: {
        if (visible)
            Qt.callLater(focusFirstControl);
    }

    Row {
        id: tiles
        width: parent.width
        spacing: CcMetrics.gridGap

        MixTile {
            width: (tiles.width - tiles.spacing) / 2
            iconName: "sports_esports"
            title: "Game"
            subtitle: root.mix.gameText
            available: !root.mix.nameError && root.mix.gamePercent >= 0
            audible: available && root.mix.gamePercent > 0
            onToggled: root.mix.toggleGame()
        }

        MixTile {
            width: (tiles.width - tiles.spacing) / 2
            iconName: "headset_mic"
            title: "Chat"
            subtitle: root.mix.chatText
            available: !root.mix.nameError && root.mix.chatPercent >= 0
            audible: available && root.mix.chatPercent > 0
            onToggled: root.mix.toggleChat()
        }
    }

    CcSliderRow {
        id: balance
        width: parent.width
        height: CcMetrics.tileHeight
        visible: root.mix.ready || !root.mix.issue
        sliderEnabled: root.mix.ready
        iconName: "restart_alt"
        iconLabel: "Reset to 50 / 50"
        sliderLabel: "Balance, right is more Game"
        slider.showValue: false
        onIconClicked: root.mix.setMix(50)
        onSliderValueChanged: gamePercent => root.mix.setMix(100 - gamePercent)

        Binding {
            target: balance.slider
            property: "value"
            value: root.mix.ready ? root.mix.clampPercent(root.mix.gamePercent) : 50
            when: !balance.isDragging
            restoreMode: Binding.RestoreNone
        }
    }

    MixIssueRow {
        id: issueRow
        width: parent.width
        visible: root.mix.issue !== null
        title: root.mix.issue?.title ?? ""
        detail: root.mix.issue?.detail ?? ""
        onSettingsRequested: {
            root.closePopout?.();
            PopoutService.openSettingsWithTab("plugins");
        }
    }
}
