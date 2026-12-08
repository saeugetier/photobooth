// CustomFolderDialog.qml
import QtQuick 6.5
import QtQuick.Controls 6.5
import QtQuick.Layouts 6.5
import Qt.labs.folderlistmodel 2.2
import QtQuick.VirtualKeyboard 6.5
import QtCore

Dialog {
    id: root
    modal: true
    width: 800
    height: 600
    standardButtons: Dialog.NoButton

    property url currentFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
    property bool selectFiles: false
    property url selectedFile: ""
    onCurrentFolderChanged: root.selectedFile = ""
    property var nameFilters: ["*"]

    signal canceled()

    property bool createMode: false

    Rectangle {
        anchors.fill: parent
        color: Material.background
        border.color: Material.foreground
        radius: 8

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            Text {
                text: root.selectFiles ? qsTr("Select File") : qsTr("Select Folder")
                font.pixelSize: 20
                Layout.alignment: Qt.AlignHCenter
            }

            RowLayout {
                id: breadcrumbBar
                Layout.fillWidth: true
                spacing: 4

                // Root Button "/"
                Button {
                    text: "/"
                    font.pixelSize: 14
                    onClicked: {
                        root.currentFolder = "file:///"
                        folderModel.folder = root.currentFolder
                    }
                }

                Repeater {
                    model:{
                        var path = root.currentFolder.toString().replace("file://", "")
                        var segments = path.split("/").filter(s => s.length > 0)
                        return segments
                    }

                    delegate: RowLayout {
                        spacing: 2

                        Button {
                            text: modelData === "/" ? "/" : modelData
                            font.pixelSize: 14
                            onClicked: {
                                let segments = root.currentFolder.toString().replace("file://", "").split("/").filter(s => s.length > 0)
                                let newPath = "/" + segments.slice(0, index + 1).join("/")
                                root.currentFolder = "file://" + newPath
                                folderModel.folder = root.currentFolder

                            }
                        }

                        Text {
                            text: index < breadcrumbBarRepeater.count - 1 ? " / " : ""
                            font.pixelSize: 14
                            color: Material.foreground
                        }
                    }

                    id: breadcrumbBarRepeater
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: createMode ? qsTr("Cancel") : qsTr("New Folder")
                    onClicked: {
                        createMode = !createMode
                        if (!createMode)
                            newFolderNameField.text = ""
                    }
                }
            }

            RowLayout {
                ToolSeparator {
                    Layout.fillWidth: true
                    orientation: Qt.Horizontal
                }
            }

            // Inline New Folder Creation
            RowLayout {
                visible: createMode
                Layout.fillWidth: true
                spacing: 10

                TextField {
                    id: newFolderNameField
                    placeholderText: "New folder name"
                    Layout.fillWidth: true
                    inputMethodHints: Qt.ImhNoPredictiveText
                    focus: createMode
                    onActiveFocusChanged: {
                        if (activeFocus && createMode) {
                            Qt.inputMethod.show()
                        } else {
                            Qt.inputMethod.hide()
                        }
                    }
                }

                Button {
                    text: "Create"
                    Button {
                        text: "Create"
                        onClicked: {
                            const name = newFolderNameField.text.trim()
                            if (name.length > 0) {
                                var basePath = currentFolder.toString().replace("file://", "")
                                var newPath = basePath + "/" + name
                                var success = filesystem.createFolder(newPath)
                                console.log("Folder created:", success, newPath)

                                if (success) {
                                    createMode = false
                                    newFolderNameField.text = ""
                                    Qt.inputMethod.hide()
                                }
                            }
                        }
                    }
                }
            }

            ListView {
                id: folderList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AlwaysOn
                        }

                model: FolderListModel {
                    id: folderModel
                    folder: currentFolder
                    showDirs: true
                    showFiles: root.selectFiles
                    nameFilters: root.nameFilters
                    sortField: FolderListModel.Name
                }

                delegate: Rectangle {
                    width: folderList.width
                    height: 48
                    color: root.selectFiles && !model.fileIsDir && model.fileURL === root.selectedFile ? "#ddeeff" : "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        font.pixelSize: 16
                        color: Material.foreground
                        text: model.fileIsDir ? fileName + "/" : fileName
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (model.fileIsDir) {
                                root.currentFolder = model.fileURL
                                root.selectedFile = ""
                                folderModel.folder = model.fileURL
                            } else if (root.selectFiles) {
                                root.selectedFile = model.fileURL
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 20

                Button {
                    text: "Select"
                    enabled: !root.selectFiles || root.selectedFile.toString() !== ""
                    onClicked: {
                        root.accepted()
                        root.close()
                    }
                }

                Button {
                    text: "Cancel"
                    onClicked: {
                        root.close()
                        root.canceled()
                    }
                }
            }
        }

        // Virtual Keyboard - only visible if TextField is active & createMode is on
        InputPanel {
            id: inputPanel
            y: parent.height - height
            width: parent.width > 600 ? 600 : parent.width
            visible: Qt.inputMethod.visible && createMode
            anchors.horizontalCenter: parent.horizontalCenter
            z: 100
        }
    }
}
