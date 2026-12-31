/*
 * Copyright (C) 2012 Robin Burchell <robin+nemo@viroteck.net>
 * Copyright (C) 2017-2025 Chupligin Sergey <neochapay@gmail.com>
 *
 * You may use this file under the terms of the BSD license as follows:
 *
 * "Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are
 * met:
 *   * Redistributions of source code must retain the above copyright
 *     notice, this list of conditions and the following disclaimer.
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in
 *     the documentation and/or other materials provided with the
 *     distribution.
 *   * Neither the name of Nemo Mobile nor the names of its contributors
 *     may be used to endorse or promote products derived from this
 *     software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE."
 */

import QtQuick
import Nemo
import Nemo.Controls

ListViewItemWithActions {
    id: delegate
    property bool navigationMode: true

    signal whantRemove(string file)
    signal whantInfo(var model)
    signal whantShare(string filePath, string mimeType)

    label: model.fileName
    description: model.isFile ? model.fileSize : ""
    showNext: isDir

    width: parent ? parent.width : 0
    height: Theme.itemHeightLarge

    // A picture without a thumbnail (a damaged file, no thumbnailer) shows the icon of a picture file
    iconDelegate: Component {
        Image {
            property bool failed: false
            width: parent.width
            height: parent.height
            sourceSize.width: width
            sourceSize.height: height
            fillMode: Image.PreserveAspectFit
            // Theme icons are white files: they are asked for in the text color
            source: {
                if (failed) {
                    return "image://theme/file-image-o?" + Theme.textColor
                }
                if (delegate.iconColorized && delegate.icon.startsWith("image://theme/")) {
                    return delegate.icon + "?" + Theme.textColor
                }
                return delegate.icon
            }
            onStatusChanged: {
                if (status === Image.Error) {
                    failed = true
                }
            }
        }
    }

    actions: [
        ActionButton{
            id: removeButton
            iconSource: "image://theme/trash"
            onClicked: whantRemove(model.filePath)
        },
        ActionButton{
            id: infoButton
            iconSource: "image://theme/info"
            onClicked: whantInfo(model)
        },
        ActionButton{
            id: shareButton
            iconSource: "image://theme/share-alt"
            visible: !model.isDir
            onClicked: whantShare(model.filePath, model.mimeType)
        }
    ]
}

