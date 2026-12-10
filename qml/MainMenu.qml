import QtQuick
import QtQuick.Controls
import QtQml.Models
import Qt.labs.folderlistmodel
import "scripts/utils.js" as Utils

MainMenuForm {
    id: form
    property alias collageRenderer: form.collageRenderer
    property alias iconModel: form.iconModel
    property alias settingsPinCode: settingsPassword.password
    property string selectedCollageName : ""
    property bool collageIsPrintable: true
    state: "IconNotSelected"
    signal collageSelected
    signal galleryEnter
    signal openSettings

    property real scrollPosition: 0.0
    property real scrollDuration: 50000.0

    FolderListModel
    {
        id: folderModel
        folder: applicationSettings.foldername
        nameFilters: ["*.jpg", "*.JPG"]
        showDirs: false
        sortField: FolderListModel.Unsorted
    }

    collageSelector.onSelected:
    {
        state = "IconSelected"
        selectedCollageName = collageSelector.iconName
        collageIsPrintable = collageSelector.isPrintable
    }

    continueButton.onClicked:
    {
        collageSelected()
    }

    cameraButton.onClicked:
    {
        var icon = iconModel.getIcon(0)
        selectedCollageName = icon.name
        collageIsPrintable = icon.printable
        collageSelected()
    }

    galleryButton.onClicked:
    {
        galleryEnter()
    }

    backButton.onClicked:
    {
        state = "IconNotSelected"
    }

    logoImage.source: applicationSettings.logoPath

    imageSlider.model: folderModel //Utils.shuffle(folderModel)

    onScrollPositionChanged:
    {
        imageSlider.contentY = scrollPosition * (imageSlider.contentHeight - imageSlider.height)
    }

    imageSlider.onModelChanged:
    {
        console.log("image list changed")
    }

    imageSlider.onContentHeightChanged:
    {
        console.log("list content height: " + Number(imageSlider.contentHeight).toString())
        scrollDuration = imageSlider.contentHeight * 10
        scrollAnimation.restart()
    }

    SettingsPassword {
        id: settingsPassword
        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape

        onPasswordAccepted:
        {
            openSettings()
        }
    }

    settingsButton.onClicked:
    {
        if(applicationSettings.password.length == 0 || applicationSettings.enableSettingsPassword == false)
        {
            openSettings()
        }
        else
        {
            settingsPassword.open()
        }
    }

    SequentialAnimation
    {
        id: scrollAnimation
        running: true
        loops: Animation.Infinite
        NumberAnimation{
            target: form
            property: "scrollPosition"
            from: 0.0
            to: 1.0
            duration: scrollDuration
        }
        NumberAnimation
        {
            target: form
            property: "scrollPosition"
            from: 1.0
            to: 0.0
            duration: scrollDuration
        }
    }
}



/*##^##
Designer {
    D{i:0;height:480;width:640}
}
##^##*/
