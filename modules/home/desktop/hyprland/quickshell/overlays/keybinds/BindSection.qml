import QtQuick
import QtQuick.Layouts
import "../../core"

Column {
    id: bindSection

    property var section: ({})

    width: parent ? parent.width : 0
    spacing: 4

    RowLayout {
        width: parent.width
        spacing: 6

        Text {
            text: bindSection.section.name
            color: Theme.col14
            font.pixelSize: Theme.fontSize
            font.family: Theme.fontFamily
            font.bold: true
        }

        Text {
            text: bindSection.section.items.length
            color: Theme.col3
            font.pixelSize: Theme.fontSize - 1
            font.family: Theme.fontFamily
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Qt.alpha(Theme.col1, 0.18)
        }

    }

    Grid {
        id: sectionGrid

        width: parent.width
        columns: Math.max(1, Math.floor(width / 330))
        spacing: 4

        Repeater {
            model: bindSection.section.items

            BindCard {
                entry: modelData
                width: (sectionGrid.width - sectionGrid.spacing * (sectionGrid.columns - 1)) / sectionGrid.columns
            }

        }

    }

}
