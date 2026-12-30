import QtQuick

import Nemo
import Nemo.Controls

import org.glacier.transferengine 1.0

Page {
    id: sharePage

    property string filePath
    property string mimeType

    headerTools: HeaderToolsLayout {
        showBackButton: true
        title: qsTr("Share")
    }

    ShareSheet {
        anchors.fill: parent
        // Each part of the path is encoded, so that a space, "#" or "%" in a name stays part of the name
        resources: [{
            "url": "file://" + sharePage.filePath.split("/").map(encodeURIComponent).join("/"),
            "mimeType": sharePage.mimeType
        }]

        onClosed: {
            if (pageStack.depth > 1) {
                pageStack.pop()
            }
        }
    }
}
