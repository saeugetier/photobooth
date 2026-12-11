import QtQuick
import QtMultimedia
import QtQuick.Controls
import Qt.labs.platform
import QtQml
import GPhotoCamera
import Libcamera
import Gpio
import "content"

SettingsMenuForm {
    id: form
    property alias printerEnabled: form.switchPrinter
    property alias mirrorCamera: form.switchMirrorCamera
    property alias comboBoxCameraOrientation: form.comboBoxCameraOrientation
    readonly property var neuralNetworkRuntimeModel: system.supportsRknn() ? [
        { text: "ONNX Runtime", value: "ONNX" },
        { text: "NCNN Runtime", value: "NCNN" },
        { text: "NCNN Runtime (faster preview)", value: "NCNN_LOW_RES" },
        { text: "RKNN Runtime", value: "RKNN" }
    ] : [
        { text: "ONNX Runtime", value: "ONNX" },
        { text: "NCNN Runtime", value: "NCNN" },
        { text: "NCNN Runtime (faster preview)", value: "NCNN_LOW_RES" }
    ]
    signal exitSettings

    buttonChangeSettingsPassword.onClicked: changePasswordPopup.open()

    SettingsPasswordForm {
        id: changePasswordPopup
        anchors.centerIn: parent
        width: Math.min(800, form.width - 20)
        closePolicy: Popup.CloseOnEscape
        passwordLabel.text: qsTr("New PIN:")
        passwordInput.inputMethodHints: Qt.ImhDigitsOnly
        passwordInput.validator: RegularExpressionValidator { regularExpression: /[0-9]+/ }
        okButton.enabled: passwordInput.acceptableInput && passwordInput.text.length > 0
        cancelButton.visible: true
        cancelButton.onClicked: changePasswordPopup.close()
        okButton.onClicked: changePasswordPopup.savePassword()
        passwordInput.onAccepted: changePasswordPopup.savePassword()

        onOpened: {
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
        onClosed: passwordInput.text = ""

        function savePassword() {
            if (!passwordInput.acceptableInput || passwordInput.text.length === 0)
                return
            applicationSettings.password = passwordInput.text
            applicationSettings.sync()
            close()
        }
    }

    comboBoxNeuralNetworkRuntime.model: neuralNetworkRuntimeModel

    comboWindowMode.currentIndex: applicationSettings.windowMode === Window.Maximized ? 0 : 1

    function makeCameraList()
    {
        var listModel = [];
        var i;
        var availableCameras = mediaDevices.videoInputs;
        console.log("Available Camera Count: " + Number(availableCameras.length).toString())
        for(i = 0; i < availableCameras.length; i++)
        {
            listModel.push({"text": availableCameras[i].description, "value": availableCameras[i].description})
        }
        var gphotoCameras = gphotoCamera.availableCameras();
        console.log("GPhoto Camera Count: " + Number(gphotoCameras.length).toString())
        for(i = 0; i < gphotoCameras.length; i++)
        {
            listModel.push({"text": gphotoCameras[i].text, "value": gphotoCameras[i].value})
        }
        if (form.libcamera) {
            var libcameras = form.libcamera.availableCameras();
            console.log("Libcamera Camera Count: " + Number(libcameras.length).toString())
            for(i = 0; i < libcameras.length; i++)
            {
                listModel.push({"text": libcameras[i].text, "value": libcameras[i].value})
            }
        }
        return listModel;
    }

    function applyPrinterSelection()
    {
        var index = comboBoxPrinter.find(applicationSettings.printerName)
        if (comboBoxPrinter.count > 0 && index === -1)
        {
            index = 0
        }

        console.log("Printer " + applicationSettings.printerName + " - index: " + Number(index).toString() + " of " + Number(comboBoxPrinter.count).toString())

        // Defer to run after control/model internals finish updating.
        Qt.callLater(function() {
            if (comboBoxPrinter.count === 0)
            {
                return
            }
            comboBoxPrinter.currentIndex = index
        })
    }

    GPhotoCamera {
      id: gphotoCamera
    }

    MediaDevices
    {
        id: mediaDevices
    }

    Gpiod {
        id: gpiodHelper
        enabled: false
    }

    Component.onCompleted:
    {
        versionText = "Version: " + system.getGitHash()

        if(filesystem.layoutFilesOnRemovableDrive())
        {
            buttonCopyTemplates.enabled = true
        }
        else
        {
            buttonCopyTemplates.enabled = false
        }

        if(filesystem.removableDriveMounted())
        {
            buttonCopyPhotos.enabled = true
        }
        else
        {
            buttonCopyPhotos.enabled = false
        }

        var cameraNameTemp = applicationSettings.cameraName
        comboBoxCamera.model = makeCameraList();
        var indexCamera = comboBoxCamera.indexOfValue(cameraNameTemp)
        // if not found, select first camera
        if(indexCamera === -1)
        {
            indexCamera = 0
        }
        comboBoxCamera.currentIndex = indexCamera

        applyPrinterSelection()

        // Neural network runtime
        var nnIndex = comboBoxNeuralNetworkRuntime.indexOfValue(applicationSettings.neuralNetworkRuntime)
        if (nnIndex === -1)
        {
            nnIndex = comboBoxNeuralNetworkRuntime.indexOfValue("ONNX")
        }
        comboBoxNeuralNetworkRuntime.currentIndex = nnIndex

        // Camera orientation
        var orientIndex = comboBoxCameraOrientation.indexOfValue(applicationSettings.cameraOrientation)
        comboBoxCameraOrientation.currentIndex = orientIndex

        // GPIO settings
        initGpioControls()

    }

    // Board preset defaults
    readonly property var boardPresets: ({
        "rpi":        { chip: "/dev/gpiochip0", enableLine: 23, brightnessLine: 18, pwmFreq: 1000, invertPwm: true },
        "orangepi3b": { chip: "/dev/gpiochip3", enableLine: 13, brightnessLine: 14, pwmFreq: 1000, invertPwm: true },
        "custom":     null
    })

    function initGpioControls() {
        // Populate GPIO chip combo from available hardware
        var chips = gpiodHelper.availableChips()
        comboBoxGpioChip.model = chips

        // Set saved chip selection
        var chipIdx = comboBoxGpioChip.indexOfValue(applicationSettings.gpioChip)
        if (chipIdx >= 0)
            comboBoxGpioChip.currentIndex = chipIdx

        // Populate line combos
        refreshLineComboModels(applicationSettings.gpioChip)

        // Set saved line selections
        var enableIdx = comboBoxLedEnableLine.indexOfValue(applicationSettings.gpioLedEnableLine)
        if (enableIdx >= 0)
            comboBoxLedEnableLine.currentIndex = enableIdx
        var brightnessIdx = comboBoxLedBrightnessLine.indexOfValue(applicationSettings.gpioLedBrightnessLine)
        if (brightnessIdx >= 0)
            comboBoxLedBrightnessLine.currentIndex = brightnessIdx

        // Camera wake-up line
        var wakeupIdx = comboBoxCameraWakeupLine.indexOfValue(applicationSettings.gpioCameraWakeupLine)
        if (wakeupIdx >= 0)
            comboBoxCameraWakeupLine.currentIndex = wakeupIdx

        // PWM frequency
        spinBoxPwmFrequency.value = applicationSettings.gpioPwmFrequency

        // Board preset
        var presetIdx = comboBoxBoardPreset.indexOfValue(applicationSettings.gpioBoardPreset)
        if (presetIdx >= 0)
            comboBoxBoardPreset.currentIndex = presetIdx
    }

    function refreshLineComboModels(chipPath) {
        var lines = gpiodHelper.availableLines(chipPath)
        comboBoxLedEnableLine.model = lines
        comboBoxLedBrightnessLine.model = lines
        comboBoxCameraWakeupLine.model = lines
    }

    comboBoxGpioChip.onCurrentValueChanged: {
        if (comboBoxGpioChip.currentValue && comboBoxGpioChip.currentValue !== "")
            refreshLineComboModels(comboBoxGpioChip.currentValue)
    }

    comboBoxBoardPreset.onCurrentValueChanged: {
        var preset = boardPresets[comboBoxBoardPreset.currentValue]
        if (preset) {
            // Apply preset values
            var chipIdx = comboBoxGpioChip.indexOfValue(preset.chip)
            if (chipIdx >= 0) {
                comboBoxGpioChip.currentIndex = chipIdx
            }
            refreshLineComboModels(preset.chip)

            var enableIdx = comboBoxLedEnableLine.indexOfValue(preset.enableLine)
            if (enableIdx >= 0)
                comboBoxLedEnableLine.currentIndex = enableIdx
            var brightnessIdx = comboBoxLedBrightnessLine.indexOfValue(preset.brightnessLine)
            if (brightnessIdx >= 0)
                comboBoxLedBrightnessLine.currentIndex = brightnessIdx

            spinBoxPwmFrequency.value = preset.pwmFreq
            switchInvertPwm.checked = preset.invertPwm
        }
    }

    function delay(delayTime, cb) {
        timer = new Timer();
        timer.interval = delayTime;
        timer.repeat = false;
        timer.triggered.connect(cb);
        timer.start();
    }

    CustomFolderDialog {
        id: pictureFolderDialog
        title: qsTr("Select Pictures Folder")
        anchors.centerIn: parent
        width: parent.width - 100
        height: parent.height - 100

        Timer
        {
            id: folderCheckTimer
            interval: 1000
            running: false
            repeat: false
            onTriggered: function() {
                filesystem.checkImageFolders()
                console.log("Checked folder: " + applicationSettings.foldername)
            }
        }

        onAccepted: function()
        {
            console.log("Selected folder: " + pictureFolderDialog.currentFolder)
            applicationSettings.foldername = pictureFolderDialog.currentFolder
            applicationSettings.sync()

            folderCheckTimer.start()
        }
    }

    CustomFolderDialog
    {
        id: pictureCopyFolderDialog
        title: qsTr("Select Copy Pictures Folder")
        anchors.centerIn: parent
        width: parent.width - 100
        height: parent.height - 100

        onAccepted: function()
        {
            console.log("Selected copy folder: " + pictureCopyFolderDialog.currentFolder)
            copyProgressPopup.targetPath = pictureCopyFolderDialog.currentFolder
            copyProgressPopup.open()
        }
    }

    buttonSelectPhotoDirectory.onClicked:
    {
        pictureFolderDialog.currentFolder = applicationSettings.foldername
        console.log("selecting pictures folder: " + pictureFolderDialog.currentFolder)
        pictureFolderDialog.open()
    }

    CustomFolderDialog {
        id: logoFileDialog
        title: qsTr("Select Logo")
        selectFiles: true
        nameFilters: ["*.png", "*.PNG", "*.svg", "*.SVG", "*.jpg", "*.JPG", "*.jpeg", "*.JPEG"]
        currentFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
        anchors.centerIn: parent
        width: parent.width - 100
        height: parent.height - 100

        onAccepted: function()
        {
            var target = filesystem.copyFileToDataDir(logoFileDialog.selectedFile, "logo")
            if (target.toString() !== "")
            {
                // force reload when the file name stays the same
                applicationSettings.logoPath = ""
                applicationSettings.logoPath = target
                applicationSettings.sync()
            }
        }
    }

    buttonSelectLogo.onClicked:
    {
        logoFileDialog.currentFolder = StandardPaths.writableLocation(StandardPaths.PicturesLocation)
        logoFileDialog.selectedFile = ""
        logoFileDialog.open()
    }

    buttonClearLogo.onClicked:
    {
        applicationSettings.logoPath = ""
        applicationSettings.sync()
    }

    buttonCopyPhotosCustomLocation.onClicked:
    {
        pictureCopyFolderDialog.currentFolder = StandardPaths.writableLocation(StandardPaths.HomeLocation)
        pictureCopyFolderDialog.open()
    }

    buttonClose.onClicked:
    {
        exitSettings()
    }

    buttonCopyTemplates.onClicked:
    {
        filesystem.copyLayoutFiles()
    }

    FileCopyProgress
    {
        id: copyProgressPopup
    }

    buttonCopyPhotos.onClicked:
    {
        copyProgressPopup.targetPath = filesystem.getRemovableDrivePath()
        copyProgressPopup.open()
    }

    buttonShutdown.onClicked:
    {
        system.shutdown()
    }

    buttonRestart.onClicked:
    {
        system.restart()
    }

    buttonCloseProgram.onClicked:
    {
        Qt.quit()
    }

    buttonDeletePhotos.onActivated:
    {
        filesystem.deleteAllImages()
    }

    comboBoxPrinter.onCountChanged:
    {
        applyPrinterSelection()
    }

    switchPrinter.onCheckedChanged:
    {
        if (switchPrinter.checked)
        {
            applyPrinterSelection()
        }
    }

    Connections
    {
        target: applicationSettings
        function onPrinterNameChanged()
        {
            applyPrinterSelection()
        }
    }

    Timer
    {
        interval: 1000
        running: true
        repeat: true
        onTriggered:
        {
            var date = new Date()
            var dateString = date.toLocaleString(Qt.locale(), Locale.NarrowFormat);
            labelTime.text = qsTr("Time: ") + dateString;
        }

        Component.onCompleted:
        {
            var date = new Date()
            var dateString = date.toLocaleString(Qt.locale(), Locale.NarrowFormat);
            labelTime.text = qsTr("Time: ") + dateString;
        }
    }
}
