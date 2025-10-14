import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    // Label {
    //     id: label

    //     anchors.centerIn: parent

    //     text: "Yaice"

    //     color: "white"

    //     // height: implicitHeight*Math.abs(Math.cos(labelRotation.angle/180*Math.PI))


    // }

    // Rectangle {
    //     width: label.width
    //     height: label.implicitHeight*Math.abs(Math.cos(labelRotation.angle/180*Math.PI))
    //     y: label.y
    //     color: "red"
    //     opacity: 0.5
    // }

    Column {
        anchors.fill: parent

        Item {
            id: tunnel

            width: Math.min(parent.width, parent.height-connectionSwitcher.height)
            height: width

            ShaderEffect {
                anchors.fill: parent
                anchors.margins: parent.width*0.1
                fragmentShader: "qrc:/shaders/tunnel.frag.qsb"

                antialiasing: true

                property color color: palette.accent
                property real u_time//: slider.value

                NumberAnimation on u_time {
                    id: shaderTime

                    paused: !vpnManager.connected

                    loops: NumberAnimation.Infinite
                    easing.type: Easing.Linear
                    duration: 1000
                    from: 0
                    to: 1
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: vpnManager.connected = !vpnManager.connected
            }
        }

        WheelSelector {
            id: connectionSwitcher

            // anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter

            // height: 200

            font.pixelSize: 20

            model: [{icon: {text: "🇺🇦"}, name: "Украина"},
                    {icon: {text: "🇫🇮"}, name: "Финляндия"},
                    {icon: {name: "list-add"}, name: "Нидерланды"},
                    {icon: {source: "icons/mynaui/clipboard.svg"}, name: "Вставить"},
                    {icon: {source: "icons/mynaui/scan.svg"}, name: "Сканировать"},
                    {icon: {source: "icons/mynaui/scan.svg"}, name: "Удалить"}]
        }
        
        Button {
            text: "Paste"
            onClicked: vpnManager.pasteConfig()
        }
    }
}
