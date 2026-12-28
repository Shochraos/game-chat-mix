import QtQuick
import qs.Common

Item {
    id: root

    required property real ratio
    required property real iconSize
    property bool vertical: false

    readonly property real length: iconSize * 3
    readonly property real trackThickness: Math.round(iconSize * 0.375)
    readonly property real handleLength: Math.round(iconSize * 0.75)
    readonly property real handleThickness: 2
    readonly property real gap: 2
    readonly property real handleStart: Math.round((length - handleThickness) * ratio)
    readonly property real restStart: handleStart + handleThickness + gap

    implicitWidth: vertical ? handleLength : length
    implicitHeight: vertical ? length : handleLength
    rotation: LayoutMirroring.enabled && !vertical ? 180 : 0

    component Segment: Rectangle {
        required property real start
        required property real extent
        required property real thickness

        x: root.vertical ? (root.width - thickness) / 2 : start
        y: root.vertical ? start : (root.height - thickness) / 2
        width: root.vertical ? thickness : Math.max(0, extent)
        height: root.vertical ? Math.max(0, extent) : thickness
        visible: extent > 0
    }

    Segment {
        start: 0
        extent: root.handleStart - root.gap
        thickness: root.trackThickness
        color: Theme.primary
        topLeftRadius: thickness / 2
        topRightRadius: root.vertical ? thickness / 2 : 1
        bottomLeftRadius: root.vertical ? 1 : thickness / 2
        bottomRightRadius: 1
    }

    Segment {
        start: root.restStart
        extent: root.length - root.restStart
        thickness: root.trackThickness
        color: Theme.surfaceTextAlpha
        topLeftRadius: 1
        topRightRadius: root.vertical ? 1 : thickness / 2
        bottomLeftRadius: root.vertical ? thickness / 2 : 1
        bottomRightRadius: thickness / 2
    }

    Segment {
        start: root.handleStart
        extent: root.handleThickness
        thickness: root.handleLength
        color: Theme.primary
        radius: 1
    }
}
