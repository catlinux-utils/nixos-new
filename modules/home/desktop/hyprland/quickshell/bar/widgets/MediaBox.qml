import QtQuick
import QtQuick.Layouts
import "../../core"
import "../../ui/bar"

BarBox {
    id: mediaBox

    property var player: null

    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string author: player?.trackArtist ?? ""

    visible: title !== ""
    tint: isPlaying ? Theme.col14 : Theme.col3

    BarIcon {
        text: mediaBox.isPlaying ? "󰎈" : "󰏤"
        color: mediaBox.isPlaying ? Theme.barIcon : Theme.barDim
    }

    BarText {
        text: mediaBox.author !== "" ? mediaBox.author + " - " + mediaBox.title : mediaBox.title
        color: mediaBox.isPlaying ? Theme.barText : Theme.barDim
        Layout.maximumWidth: 300
        elide: Text.ElideRight
    }

}
