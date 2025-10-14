import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Disillusion
import Qt.labs.folderlistmodel

ApplicationWindow {
    id: window

    width: 420
    height: 800
    visible: true
    title: qsTr("Disillusion")

    palette {
        accent: "#ffbb37"
        brightText: "#eeba45"
        buttonText: "#afa187"
        highlight: "#ffbb37"
        text: "white"
        window: "black"
    }

    flags: Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint | Qt.WindowStaysOnTopHint

    FontLoader {
        source: "fonts/OPTIRadiant-Bold.otf"
    }

    header: MouseArea {
        height: window.SafeArea.margins.top
        onPressed: window.startSystemMove()
    }

    MouseArea {
        anchors.fill: parent
        onPressed: window.startSystemMove()
        // z: 1
        Rectangle {
            anchors.fill: parent
            color: "red"
        }
    }

    VpnManager {
        id: vpnManager
    }

    Page {
        anchors.fill: parent

        header: Item {
            // visible: Qt.platform.os != "osx" && Qt.platform.os != "linux"

            width: parent.width
            height: 48

            Label {
                anchors.centerIn: parent
                text: "DISILLUSION"
                font.family: "OPTIRadiant"
                font.pixelSize: 25
                // font.weight: Font.DemiBold
                color: palette.accent
            }
        }

        footer: RowLayout {
            id: navbar

            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
            }

            Item {
                width: parent.width/5
            }

            Repeater {
                model: pageView.contentChildren

                NavbarButton {
                    action: model.action
                    checkable: true
                    checked: pageView.currentIndex == index
                    onClicked: pageView.currentIndex = index
                }
            }

            Item {
                width: parent.width/5
            }
        }

        SwipeView {
            id: pageView

            anchors.fill: parent

            currentIndex: 1

            interactive: false

            Page {
                property Action action: Action {
                    icon.source: "icons/meteor/share.svg"
                    text: "Поделиться"
                }
                Label {
                    anchors.centerIn: parent
                    color: palette.accent
                    text: "left page"
                }

                HapticFeedback {
                    id: haptic

                    type: HapticFeedback.Selection
                }
                Tumbler {
                    model: 50
                    onCurrentIndexChanged: haptic.trigger()
                }
            }

            MainPage {
                property Action action: Action {
                    icon.source: "icons/meteor/home.svg"
                    text: "Главная"
                }
            }

            Page {
                property Action action: Action {
                    icon.source: "icons/meteor/gear.svg"
                    text: "Настройки"
                }
                Label {
                    anchors.centerIn: parent
                    color: palette.accent
                    text: "right page"
                }
            }
        }
    }
}
