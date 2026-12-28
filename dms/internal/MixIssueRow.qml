import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.ControlCenter

Item {
    id: root

    required property string title
    required property string detail

    signal settingsRequested

    function focusAction() {
        settingsButton.forceActiveFocus(Qt.OtherFocusReason);
    }

    implicitHeight: Math.max(CcMetrics.tileHeight, message.implicitHeight + CcMetrics.tilePadding * 2)

    Column {
        id: message
        anchors.left: parent.left
        anchors.leftMargin: CcMetrics.tilePadding
        anchors.right: settingsButton.left
        anchors.rightMargin: Theme.spacingM
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingXXS

        StyledText {
            width: parent.width
            text: root.title
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.surfaceText
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }

        StyledText {
            width: parent.width
            visible: text.length > 0
            text: root.detail
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            maximumLineCount: 5
        }
    }

    DButton {
        id: settingsButton
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        variant: "tonal"
        text: "Open Plugins"
        onClicked: root.settingsRequested()
    }
}
