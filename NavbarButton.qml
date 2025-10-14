import QtQuick
import QtQuick.Controls.impl
import QtQuick.Layouts
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property color color: control.checked || control.highlighted ? control.palette.brightText :
                          control.flat && !control.down ? (control.visualFocus ? control.palette.highlight : control.palette.windowText) : control.palette.buttonText

    Behavior on color {
        ColorAnimation {
            duration: 200
        }
    }

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding

    Layout.fillWidth: true
    Layout.preferredWidth: 0

    display: IconLabel.TextUnderIcon
    checkable: true

    padding: 6
    horizontalPadding: padding + 2
    spacing: 6

    icon.width: 24
    icon.height: 24
    icon.color: control.color

    contentItem: IconLabel {
        spacing: control.spacing
        mirrored: control.mirrored
        display: control.display

        icon: control.icon
        text: control.text
        font: control.font
        color: control.color
    }
}
