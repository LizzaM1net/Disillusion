import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import Disillusion

Control {
    id: control

    height: font.pixelSize * visibleItemCount
    width: metrics.width/model.length + font.pixelSize + 6

    property real visibleItemCount: 5

    property alias model: view.model

    TextMetrics {
        id: metrics

        font: control.font

        text: {
            var allnames = ""
            for (var i in view.model) {
                allnames += view.model[i].name
            }
            return allnames
        }
    }

    HapticFeedback {
        id: haptic

        type: HapticFeedback.Selection
    }

    contentItem: ListView {
        id: view

        anchors.fill: parent

        highlightRangeMode: ItemView.StrictlyEnforceRange
        preferredHighlightBegin: (height - height / control.visibleItemCount) / 2
        preferredHighlightEnd: (height + height / control.visibleItemCount) / 2

        displayMarginBeginning: Math.PI*height/4-height/2
        displayMarginEnd: Math.PI*height/4-height/2

        currentIndex: 2

        ListViewSnap.onSnapped: {
            haptic.trigger()
            haptic.prepare()
        }

        onDragStarted: haptic.prepare()

        onMovementEnded: {
            currentItem.activated()
        }
        onCurrentItemChanged: {
            if (!moving) {
                currentItem.activated()
            }
        }

        // delegate: MouseArea {
        //     id: delegate

        //     required property int index
        //     required property string text
        //     required property string icon

        //     property real scrollDelta: (y-view.contentY-2*font.pixelSize)/(view.height*Math.PI/4)

        //     visible: scrollDelta >= -1 && scrollDelta <= 1

        //     height: font.pixelSize
        //     width: iconLabel.width

        //     opacity: 1-Math.abs(scrollDelta)

        //     transform: [
        //         Rotation {
        //             axis.x: 1
        //             axis.z: 0
        //             origin.x: view.width/2
        //             origin.y: font.pixelSize/2
        //             angle: -90*scrollDelta
        //         },
        //         Translate {
        //             y: -delegate.y+view.contentY+2*font.pixelSize+Math.sin(Math.PI/2*scrollDelta)*view.height/2
        //             // x: scrollDelta*10
        //         }
        //     ]

        //     onClicked: view.currentIndex = index

        //     IconLabel {
        //         id: iconLabel

        //         anchors.verticalCenter: parent.verticalCenter
        //         // x: parent.width/2-control.font.pixelSize
        //         text: delegate.text
        //         icon {
        //             name: delegate.icon
        //             height: control.font.pixelSize
        //             width: control.font.pixelSize
        //         }
        //         color: "white"

        //         Rectangle {
        //             anchors.fill: parent
        //             color: "white"
        //             opacity: 0.1
        //         }
        //     }

        //     Rectangle {
        //         height: parent.height
        //         width: 5
        //         color: "white"
        //     }

        //     Rectangle {
        //         x: view.width/2
        //         height: parent.height
        //         width: 5
        //         color: "white"
        //     }
        // }

        // delegate: IconLabel {
        //     id: delegate

        //     required property int index
        //     required property string name
        //     required property string iconName

        //     property real scrollDelta: (y-view.contentY-2*control.font.pixelSize)/(view.height*Math.PI/4)

        //     visible: scrollDelta >= -1 && scrollDelta <= 1

        //     opacity: 1-Math.abs(scrollDelta)

        //     color: view.currentIndex === index ? control.palette.accent : control.palette.text
        //     Behavior on color {
        //         ColorAnimation {
        //             duration: 200
        //         }
        //     }

        //     icon {
        //         // name: iconName
        //         // source: iconName
        //         name: iconName.indexOf("/") === -1 ? iconName : ""
        //         source: iconName.indexOf("/") !== -1 ? iconName : ""
        //         // height: control.font.pixelSize
        //         // width: control.font.pixelSize
        //         color: "white"
        //     }

        //     spacing: 6

        //     text: name
        //     font: control.font

        //     transform: [
        //         Rotation {
        //             axis.x: 1
        //             axis.z: 0
        //             origin.x: view.width/2
        //             origin.y: control.font.pixelSize/2
        //             angle: -90*scrollDelta
        //         },
        //         Translate {
        //             y: -delegate.y+view.contentY+2*control.font.pixelSize+Math.sin(Math.PI/2*scrollDelta)*view.height/2
        //         }
        //     ]

        //     MouseArea {
        //         anchors.fill: parent
        //         onClicked: view.currentIndex = index
        //     }

        //     Component.onCompleted: print(icon.width)

        //     IconImage {
        //         anchors.left: parent.right
        //         // source: iconName
        //         color: palette.accent
        //         name: iconName.indexOf("/") === -1 ? iconName : ""
        //         source: iconName.indexOf("/") !== -1 ? iconName : ""
        //         // width: 16
        //         // height: 16
        //         // onWidthChanged: print(width)
        //         // Component.onCompleted: print(width, paintedWidth, implicitWidth)
        //     }
        // }

        delegate: MouseArea {
            id: delegate

            required property int index
            required property string name
            required property var icon

            property color color: view.currentIndex === index ? control.palette.accent : control.palette.text
            Behavior on color {
                ColorAnimation {
                    duration: 200
                }
            }

            height: row.height
            width: row.width

            onClicked: view.currentIndex = index

            signal activated
            onActivated: print("Activated", delegate.name)

            Row {
                id: row

                IconLabel {
                    icon.source: delegate.icon.source ?? ""
                    icon.name: delegate.icon.name ?? ""
                    icon.color: "white"
                    icon.width: control.font.pixelSize
                    icon.height: control.font.pixelSize
                    text: delegate.icon.text ?? ""
                    height: control.font.pixelSize
                    width: control.font.pixelSize
                    // color: delegate.color
                }

                Label {
                    text: delegate.name
                    color: delegate.color
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "white"
            opacity: 0.1
        }
    }
}
