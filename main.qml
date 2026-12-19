pragma ComponentBehavior: Bound
// -----------------------------------------------------------------------
// File: main.qml
// Description: Root ApplicationWindow with screen routing and controller bindings
// Part of: Smart Ventilator and Respiratory Monitoring UI
// -----------------------------------------------------------------------

import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.VirtualKeyboard
import QtQuick.VirtualKeyboard.Settings
import QtMultimedia

import "qml/styles"
import "qml/components/navigation"
import "qml/components/indicators"
import "qml/screens"

ApplicationWindow {
    id: root
    width: 1920
    height: 1080
    minimumWidth: 1366
    minimumHeight: 768
    visibility: Window.Maximized
    visible: true
    color: Colors.background
    title: qsTr("ICU Smart Ventilator Demo")

    property var patientModel: patientController
    property var ventilatorModel: ventilatorController
    property var alarmModel: alarmController
    property var eventModel: eventController
    property string currentScreen: "login"
    property string operatorRole: ""
    property bool ventilationActive: ventilatorModel.running
    property bool alarmVisible: alarmModel.active
    property bool splashActive: true
    property string clinicalAutomationStatus: ""
    property real pageOffset: 0

    // Keep the focused editor inside each scroll view and the visible page.
    function revealFocusedEditor() {
        var editor = root.activeFocusItem
        if (!keyboard.active || !editor) {
            root.pageOffset = 0
            return
        }

        var ancestor = editor.parent
        var inPage = false
        while (ancestor) {
            if (ancestor === screenHost) {
                inPage = true
                break
            }
            if (ancestor.contentItem && typeof ancestor.contentY === "number"
                    && ancestor.contentHeight > ancestor.height) {
                var point = editor.mapToItem(ancestor.contentItem, 0, 0)
                var top = ancestor.contentY
                var bottom = top + ancestor.height
                if (point.y < top + 12)
                    ancestor.contentY = Math.max(ancestor.originY, point.y - 12)
                else if (point.y + editor.height > bottom - 12)
                    ancestor.contentY = Math.min(
                        ancestor.originY + ancestor.contentHeight - ancestor.height,
                        point.y + editor.height + 12 - ancestor.height)
            }
            ancestor = ancestor.parent
        }
        if (!inPage)
            return

        var position = editor.mapToItem(pageViewport, 0, 0)
        var offset = root.pageOffset
        if (position.y < 12)
            offset += position.y - 12
        else if (position.y + editor.height > pageViewport.height - 12)
            offset += position.y + editor.height + 12 - pageViewport.height
        root.pageOffset = Math.max(0, Math.min(offset, screenHost.height - pageViewport.height))
    }

    onActiveFocusItemChanged: Qt.callLater(root.revealFocusedEditor)

    function updateColorMode() {
        var mode = appSettings.dayNightMode
        var hour = new Date().getHours()
        var nightStart = appSettings.nightStartHour
        var dayStart = appSettings.dayStartHour
        var scheduledNight = nightStart > dayStart
            ? (hour >= nightStart || hour < dayStart)
            : (hour >= nightStart && hour < dayStart)
        Colors.nightMode = mode === "Night"
            || (mode === "Automatic" && scheduledNight)
    }

    function navigateToScreen() {
        if (root.currentScreen === "login")
            return loginScreen
        if (root.currentScreen === "standby")
            return standbyScreen
        if (root.currentScreen === "patient")
            return patientScreen
        if (root.currentScreen === "modes")
            return modeScreen
        if (root.currentScreen === "controls")
            return controlsScreen
        if (root.currentScreen === "trends")
            return trendsScreen
        if (root.currentScreen === "loops")
            return loopsScreen
        if (root.currentScreen === "clinical")
            return clinicalScreen
        if (root.currentScreen === "alarms")
            return alarmScreen
        if (root.currentScreen === "system")
            return systemScreen
        if (root.currentScreen === "events")
            return eventsScreen
        if (root.currentScreen === "tools")
            return toolsScreen
        if (root.currentScreen === "layout")
            return layoutScreen
        if (root.currentScreen === "target")
            return targetScreen
        if (root.currentScreen === "settings")
            return settingsScreen
        if (root.currentScreen === "shutdown")
            return shutdownScreen
        if (root.currentScreen === "emergency")
            return emergencyScreen
        return monitoringScreen
    }

    header: AppHeader {
        id: header
        visible: !root.splashActive && root.currentScreen !== "login"
        alarmData: alarmModel
        clockData: clockController
        showAlarm: root.alarmVisible
        mode: ventilatorModel.mode
        patientCategory: patientModel.category
        patientData: patientModel
        automationStatus: root.clinicalAutomationStatus
        onEmergencyRequested: root.currentScreen = "emergency"
        onShutdownRequested: root.currentScreen = "shutdown"
    }

    Item {
        id: pageViewport
        anchors.fill: parent
        clip: true
        onHeightChanged: Qt.callLater(root.revealFocusedEditor)

        Control {
            id: screenHost
            width: parent.width
            y: -root.pageOffset
            height: parent.height + (keyboard.active ? keyboard.height + inputPreview.height : 0)
            leftPadding: Spacing.screenMargin
            rightPadding: Spacing.screenMargin

            contentItem: Loader {
                id: screenLoader
                active: !root.splashActive
                asynchronous: true
                sourceComponent: navigateToScreen()
            }
        }
    }

    SystemStatusBanner {
        id: systemStatusBanner
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: Spacing.screenMargin
        anchors.rightMargin: Spacing.screenMargin
        anchors.topMargin: root.header && root.header.visible
                           ? root.header.height + Spacing.screenMargin_8
                           : Spacing.screenMargin_8
        z: 900
        visible: !root.splashActive && root.currentScreen !== "login" && active
        databaseData: databaseManager
        ventilatorData: ventilatorModel
    }

    footer: Item {
        id: footerArea
        readonly property real navigationHeight: bottomNav.visible ? bottomNav.implicitHeight : 0
        implicitHeight: navigationHeight + (keyboard.active ? inputPreview.height + keyboard.height : 0)
        height: implicitHeight

        BottomNavigation {
            id: bottomNav
            width: parent.width
            height: footerArea.navigationHeight
            y: 0
            visible: !root.splashActive && root.currentScreen !== "login"
            padding: Spacing.screenMargin
            currentScreen: root.currentScreen
            onNavigate: function(screen) {
                if (screen === "monitoring" && !root.ventilatorModel.running) {
                    if (!root.ventilatorModel.requestStartVentilation())
                        return
                }
                root.currentScreen = screen
            }
        }

        Rectangle {
            id: inputPreview
            anchors.bottom: keyboard.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: keyboard.width
            height: Math.min(140, Math.max(88, root.height * 0.12))
            visible: keyboard.active
            color: Colors.surface
            border.color: Colors.line

            readonly property var editor: root.activeFocusItem
            readonly property string value: {
                var item = inputPreview.editor
                if (!item || typeof item.cursorPosition !== "number" || typeof item.text !== "string")
                    return ""
                if ((typeof item.echoMode === "number" && item.echoMode !== TextInput.Normal)
                        || (item.inputMethodHints & Qt.ImhSensitiveData))
                    return "密码输入中"
                if (typeof item.displayText === "string")
                    return item.displayText
                var preedit = item.preeditText || ""
                return item.text.slice(0, item.cursorPosition) + preedit
                    + item.text.slice(item.cursorPosition)
            }

            Row {
                id: previewActions
                anchors.top: parent.top
                anchors.right: parent.right
                height: 42
                spacing: 8

                Button {
                    text: "中文 / EN"
                    focusPolicy: Qt.NoFocus
                    onClicked: VirtualKeyboardSettings.locale =
                        VirtualKeyboardSettings.locale === "zh_CN" ? "en_US" : "zh_CN"
                }
                Button {
                    text: "收起键盘"
                    focusPolicy: Qt.NoFocus
                    onClicked: Qt.inputMethod.hide()
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: previewActions.verticalCenter
                text: "当前输入"
                color: Colors.textMuted
                font.pixelSize: 18
            }

            Flickable {
                id: previewScroll
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: previewActions.bottom
                anchors.bottom: parent.bottom
                anchors.margins: 10
                clip: true
                contentWidth: width
                contentHeight: previewText.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                onContentHeightChanged: contentY = Math.max(0, contentHeight - height)

                Text {
                    id: previewText
                    width: previewScroll.width
                    text: inputPreview.value.length ? inputPreview.value : "请输入内容"
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    color: inputPreview.value.length ? Colors.textPrimary : Colors.textMuted
                    font.pixelSize: 22
                }
            }
        }

        InputPanel {
            id: keyboard
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width, 1000)
            visible: active
            onActiveChanged: Qt.callLater(root.revealFocusedEditor)
        }
    }

    SplashScreen {
        anchors.fill: parent
        visible: root.splashActive
        softwareVersion: appSettings.softwareVersion
        operatingHours: appSettings.operatingHours
        onFinished: root.splashActive = false
    }

    Component.onCompleted: {
        VirtualKeyboardSettings.activeLocales = ["en_US", "zh_CN"]
        VirtualKeyboardSettings.locale = "zh_CN"
        root.updateColorMode()
    }

    Connections {
        target: appSettings
        function onDayNightModeChanged() {
            root.updateColorMode()
        }
        function onDayNightScheduleChanged() {
            root.updateColorMode()
        }
    }

    // Navigate to login screen when user logs out from any screen.
    Connections {
        target: userController
        function onSessionChanged() {
            if (!userController.loggedIn) {
                root.operatorRole = ""
                root.currentScreen = "login"
            }
        }
    }

    Timer {
        interval: 60000
        running: appSettings.dayNightMode === "Automatic"
        repeat: true
        onTriggered: root.updateColorMode()
    }

    // IEC 60601-1-8 alarm audio: always alive in the root window so the
    // alarm tone plays regardless of which screen is currently loaded.
    MediaPlayer {
        id: alarmAudioPlayer
        source: "qrc:/qml/assets/audio/alarm_tone.wav"
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            volume: root.alarmModel.audioActive ? appSettings.audioVolume / 100.0 : 0.0
        }
    }

    Connections {
        target: root.alarmModel
        function onAudioChanged() {
            if (root.alarmModel.audioActive)
                alarmAudioPlayer.play()
            else
                alarmAudioPlayer.stop()
        }
    }

    // Global interaction detector to reset the screen lock timer.
    MouseArea {
        anchors.fill: parent
        z: 999
        propagateComposedEvents: true
        onPressed: function(mouse) {
            screenLock.resetTimer()
            mouse.accepted = false
        }
    }

    ScreenLockOverlay {
        id: screenLock
        anchors.fill: parent
        timeoutSeconds: userController.lockTimeoutSeconds
    }

    Component {
        id: loginScreen
        LoginScreen {
            userControllerData: userController
            onLoginAccepted: function(role) {
                root.operatorRole = role
                root.currentScreen = "standby"
            }
        }
    }

    Component {
        id: standbyScreen
        StandbyScreen {
            patientData: patientModel
            ventilatorData: ventilatorModel
            onStartRequested: {
                if (root.ventilatorModel.requestStartVentilation())
                    root.currentScreen = "monitoring"
            }
            onSetupRequested: {
                root.ventilatorModel.runCalibration()
                root.currentScreen = "patient"
            }
        }
    }

    Component {
        id: patientScreen
        PatientSetupScreen {
            patientData: patientModel
            onContinueRequested: root.currentScreen = "modes"
        }
    }

    Component {
        id: modeScreen
        ModeSelectionScreen {
            ventilatorData: ventilatorModel
            onModeConfirmed: {
                if (root.ventilatorModel.requestStartVentilation())
                    root.currentScreen = "monitoring"
            }
        }
    }

    Component {
        id: monitoringScreen
        MonitoringScreen {
            patientData: patientModel
            ventilatorData: ventilatorModel
            alarmData: alarmModel
            layoutPreset: appSettings.monitoringLayout
        }
    }

    Component {
        id: controlsScreen
        ControlsScreen {
            patientData: root.patientModel
            ventilatorData: ventilatorModel
        }
    }

    Component {
        id: trendsScreen
        TrendsScreen {
            ventilatorData: ventilatorModel
            databaseData: databaseManager
        }
    }

    Component {
        id: loopsScreen
        LoopsScreen {
            ventilatorData: ventilatorModel
        }
    }

    Component {
        id: clinicalScreen
        ClinicalScreen {
            patientData: patientModel
            ventilatorData: ventilatorModel
            eventData: eventModel
            databaseData: databaseManager
            alarmData: alarmModel
            appSettingsData: appSettings
            onGlobalStatusChanged: root.clinicalAutomationStatus = globalStatus
            Component.onCompleted: root.clinicalAutomationStatus = globalStatus
        }
    }

    Component {
        id: alarmScreen
        AlarmCenterScreen {
            alarmData: alarmModel
        }
    }

    Component {
        id: systemScreen
        SystemDiagnosticsScreen {
            clockData: clockController
            appSettingsData: appSettings
        }
    }

    Component {
        id: eventsScreen
        EventsScreen {
            alarmData: alarmModel
            eventData: eventModel
        }
    }

    Component {
        id: toolsScreen
        ToolsScreen {
            ventilatorData: ventilatorModel
            alarmData: alarmModel
            eventData: eventModel
        }
    }

    Component {
        id: layoutScreen
        LayoutScreen {
            patientData: patientModel
            ventilatorData: ventilatorModel
            appSettingsData: appSettings
        }
    }

    Component {
        id: targetScreen
        TargetScreen {
            ventilatorData: ventilatorModel
        }
    }

    Component {
        id: shutdownScreen
        ShutdownScreen {
            ventilatorData: ventilatorModel
            alarmData: alarmModel
            onShutdownConfirmed: root.currentScreen = "standby"
            onShutdownCancelled: root.currentScreen = "monitoring"
        }
    }

    Component {
        id: emergencyScreen
        EmergencyScreen {
            ventilatorData: ventilatorModel
            alarmData: alarmModel
            onExitEmergency: root.currentScreen = "monitoring"
        }
    }

    Component {
        id: settingsScreen
        SettingsScreen {
            appSettingsData: appSettings
            userControllerData: userController
            clockData: clockController
        }
    }
}
