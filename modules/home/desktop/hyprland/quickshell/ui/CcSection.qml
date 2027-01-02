import ".."
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: section

    default property alias content: secCol.data

    Layout.fillWidth: true
    radius: 6
    color: Qt.alpha(Theme.col1, 0.10)
    border.width: 0
    implicitHeight: secCol.implicitHeight + 16

    ColumnLayout {
        id: secCol

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 8
        }

        spacing: 8
    }

}
