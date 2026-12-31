/*
 * Copyright (C) 2020-2025 Chupligin Sergey <neochapay@gmail.com>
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
import QtQuick.Controls as QQC
import Nemo
import Nemo.Controls
import Nemo.Filemuncher

Page {
    id: textViewPage
    property alias viewFile: fileTools.path

    headerTools:  HeaderToolsLayout {
        id: header
        title: qsTranslate("DirectoryPage", "File manager")
        showBackButton: true
    }

    Component.onCompleted: {
        fileTools.loadFileContent()
    }

    FileTools{
        id: fileTools

        onFileContentChanged: function(content) {
            textView.text = content;
        }
    }

    Rectangle {
        id: fileName
        height: Theme.itemHeightLarge
        color: Theme.accentColor
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right

        Label {
            anchors.left: parent.left
            anchors.leftMargin: Theme.itemSpacingLarge
            anchors.right: parent.right
            anchors.rightMargin: Theme.itemSpacingLarge
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideLeft
            text: viewFile
        }
    }

    Flickable {
        id: textFlickable
        anchors.top: fileName.bottom
        anchors.topMargin: Theme.itemSpacingMedium
        anchors.left: parent.left
        anchors.leftMargin: Theme.itemSpacingLarge
        anchors.right: parent.right
        anchors.rightMargin: Theme.itemSpacingLarge
        anchors.bottom: parent.bottom
        contentHeight: truncatedLabel.visible ? truncatedLabel.y + truncatedLabel.height : textView.height
        clip: true

        QQC.TextArea {
            id: textView
            width: textFlickable.width
            // At least as high as the view, so that a tap below a short text clears the selection
            height: Math.max(implicitHeight, textFlickable.height)
            padding: 0
            leftPadding: 0
            background: null
            readOnly: true
            // A drag scrolls the text or goes back; press and hold selects a word instead
            selectByMouse: false
            persistentSelection: true
            wrapMode: TextEdit.Wrap
            color: Theme.textColor
            selectedTextColor: Theme.textColor
            selectionColor: Theme.accentColor
            font.pixelSize: Theme.fontSizeMedium
            font.family: Theme.fontFamily
            font.styleName: Theme.fontStyleName

            TapHandler {
                id: selectHandler
                onLongPressed: {
                    textView.forceActiveFocus()
                    textView.cursorPosition = textView.positionAt(selectHandler.point.position.x,
                                                                  selectHandler.point.position.y)
                    textView.selectWord()
                    var wordEnd = textView.positionToRectangle(textView.selectionEnd)
                    editMenu.popup(wordEnd.x, wordEnd.y + wordEnd.height)
                }
                onTapped: textView.deselect()
            }

            QQC.Menu {
                id: editMenu
                background: Rectangle {
                    implicitWidth: Theme.itemWidthMedium
                    color: Theme.backgroundColor
                    border.color: Theme.fillDarkColor
                    border.width: 1
                }
                delegate: QQC.MenuItem {
                    id: menuItem
                    objectName: menuItem.action ? menuItem.action.objectName : ""
                    implicitWidth: Theme.itemWidthMedium
                    implicitHeight: Theme.itemHeightSmall
                    contentItem: Label {
                        text: menuItem.text
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: menuItem.highlighted ? Theme.fillDarkColor : "transparent"
                    }
                }

                QQC.Action {
                    objectName: "copyAction"
                    text: qsTr("Copy")
                    onTriggered: textView.copy()
                }
                QQC.Action {
                    objectName: "selectAllAction"
                    text: qsTr("Select all")
                    onTriggered: textView.selectAll()
                }
            }
        }

        Label {
            id: truncatedLabel
            anchors.top: textView.bottom
            anchors.topMargin: Theme.itemSpacingMedium
            width: textFlickable.width
            visible: fileTools.truncated
            wrapMode: Text.Wrap
            font.italic: true
            text: qsTr("This file is too large: only its beginning is shown.")
        }
    }
}
