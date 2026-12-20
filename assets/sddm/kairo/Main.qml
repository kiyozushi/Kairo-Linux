import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtCore

Rectangle {
    id: root
    color: "#10101b"
    readonly property bool demo: typeof sddm === "undefined"
    property string customName: demo ? "" : (config.CustomName || "")
    property string customWallpaper: demo ? "" : (config.CustomWallpaper || "")
    readonly property bool hasCustom: customName.length > 0 && /^[a-zA-Z0-9_-]+[.](png|jpg|jpeg|webp)$/i.test(customWallpaper)
    readonly property bool custom: hasCustom && choice === 6
    property var names: ["Midnight","Sakura","Aurora","Eclipse","Frost","Sunset"].concat(hasCustom ? [customName] : [])
    property int choice: demo ? 0 : Math.max(0,names.indexOf(config.Palette))
    Settings {
        id: paletteSettings

        location: root.demo
            ? Qt.resolvedUrl("preview-settings.ini")
            : "file:///var/lib/kairo-theme/palette.ini"

        property string savedPalette: ""
    }
    readonly property color accent: custom ? (config.CustomAccent || "#a78bfa") : ["#a78bfa","#fd99b0","#02f896","#fb0025","#80d1fe","#fd7b00"][choice]
    readonly property color second: custom ? (config.CustomSecondary || "#67e8f9") : ["#67e8f9","#fde7cf","#85fcf6","#cccfd7","#ebf4fe","#f92778"][choice]

    property date now: new Date()
    property string message: ""
    property bool pending: false
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Image {
        anchors.fill: parent
        source: root.custom ? "wallpapers/" + root.customWallpaper : "wallpapers/Kairo-" + root.names[root.choice] + "-1920x1080.png"
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill: parent; color: "#55070916" }
    Row {
        x: 32; y: 28; spacing: 10
        KairoMark { width: 30; height: 30; ink: root.accent; dot: root.second }
        Text { text: "Kairo Linux"; color: "white"; font.pixelSize: 20; font.bold: true }
    }
    component ActionKey: Button {
        id: key
        implicitHeight: 38
        implicitWidth: label.implicitWidth + 30
        background: Rectangle {
            radius: 14
            color: key.hovered ? "#36354b" : "#df141422"
            border.color: key.visualFocus ? root.second : "#44ffffff"
        }
        contentItem: Text {
            id: label
            text: key.text; color: "white"; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 30; y: 24; spacing: 10
        ActionKey { text: "Restart"; visible: root.demo || sddm.canReboot; onClicked: confirm.ask(true) }
        ActionKey { text: "Shut down"; visible: root.demo || sddm.canPowerOff; onClicked: confirm.ask(false) }
    }
    Column {
        x: root.width * 0.075; anchors.verticalCenter: parent.verticalCenter
        visible: root.width >= 850
        Text { text: Qt.formatTime(root.now,"HH:mm"); font.pixelSize: Math.min(112,root.width*0.093); font.weight: Font.Light; color: "white" }
        Text { text: Qt.formatDate(root.now,"dddd, d MMMM"); color: root.second; font.pixelSize: 22 }
    }
    Rectangle {
        width: Math.min(364,root.width-24); height: 396
        x: root.width >= 850 ? root.width*0.935-width : (root.width-width)/2
        anchors.verticalCenter: parent.verticalCenter
        radius: 28; color: "#f010101e"; border.color: Qt.alpha(root.accent,0.55)
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 28; spacing: 10
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 62; height: 62; radius: 31; color: root.accent; clip: true
                Text { anchors.centerIn: parent; text: user.text.slice(0,1).toUpperCase() || "K"; font.pixelSize: 28; color: "#111120" }
                Image {
                    anchors.fill: parent; fillMode: Image.PreserveAspectCrop
                    source: !root.demo && user.text === userModel.lastUser && user.text.match(/^[a-zA-Z0-9_-]+$/) ? "file:///usr/share/sddm/faces/"+user.text+".face.icon" : ""
                }
            }
            Text { Layout.alignment: Qt.AlignHCenter; text: "Welcome back"; font.pixelSize: 24; color: "white" }
            component Field: TextField {
                Layout.fillWidth: true; Layout.preferredHeight: 44
                color: "white"; placeholderTextColor: "#bdbbcf"; leftPadding: 14; font.pixelSize: 16
                background: Rectangle { color: "#232335"; radius: 12; border.color: parent.activeFocus ? root.accent : "#414159" }
            }
            Field {
                id: user; placeholderText: "Username"; text: root.demo ? "kairo" : userModel.lastUser
                onAccepted: pass.forceActiveFocus()
            }
            Field {
                id: pass; placeholderText: root.demo ? "Preview only • input disabled" : "Password"
                echoMode: TextInput.Password; readOnly: root.demo
                onAccepted: root.submit()
            }
            Button {
                id: go; Layout.fillWidth: true; Layout.preferredHeight: 44
                enabled: !root.pending
                onClicked: root.submit()
                background: Rectangle { radius: 12; color: go.hovered || go.visualFocus ? root.second : root.accent }
                contentItem: Text { text: root.pending ? "Signing in…" : "Sign in  →"; font.bold: true; font.pixelSize: 16; color: "#10101b"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
            Text { text: root.message; color: "#ffc2ce"; font.pixelSize: 13; Layout.alignment: Qt.AlignHCenter }
            ComboBox {
                id: sessions; Layout.fillWidth: true
                model: root.demo ? ["Niri (Wayland)"] : sessionModel
                textRole: root.demo ? "" : "name"
                currentIndex: root.demo ? 0 : Math.max(0,sessionModel.lastIndex)
                Layout.preferredHeight: 42
                leftPadding: 14
                rightPadding: 40
                background: Rectangle {
                    radius: 12
                    color: "#232335"
                    border.color: sessions.activeFocus || sessions.hovered || sessions.down ? root.accent : "#414159"
                }
                contentItem: Text {
                    text: sessions.displayText
                    color: "white"
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                indicator: Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: "❯"
                    color: root.accent
                    rotation: sessions.popup.visible ? -90 : 90
                }
                delegate: ItemDelegate {
                    required property int index
                    width: sessions.width - 12
                    height: 36
                    highlighted: sessions.highlightedIndex === index
                    contentItem: Text {
                        text: sessions.textAt(parent.index)
                        color: "white"
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    background: Rectangle {
                        radius: 8
                        color: parent.highlighted ? Qt.alpha(root.accent,0.26) : "transparent"
                    }
                }
                popup: Popup {
                    y: sessions.height + 5
                    width: sessions.width
                    padding: 6
                    margins: 8
                    implicitHeight: Math.min(192, contentItem.implicitHeight + 12)
                    background: Rectangle { radius: 12; color: "#191928"; border.color: root.accent }
                    contentItem: ListView {
                        implicitHeight: contentHeight
                        clip: true
                        model: sessions.delegateModel
                        currentIndex: sessions.highlightedIndex
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }
        }
    }
    ActionKey {
        x: 30; anchors.bottom: parent.bottom; anchors.bottomMargin: 24
        text: root.names[root.choice] + "   ›"
        onClicked: {
            root.choice = (root.choice + 1) % root.names.length

            if (!root.demo) {
                paletteSettings.savedPalette = root.names[root.choice]
                paletteSettings.sync()
            }
        }
    }
    Text {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 32
        text: root.demo ? "PREVIEW ONLY" : "Define your system."
        color: "white"; font.letterSpacing: 1.5
    }
    Dialog {
        id: confirm; anchors.centerIn: parent; modal: true; property bool restart
        function ask(value) { restart=value; title=value ? "Restart computer?" : "Shut down computer?"; open() }
        standardButtons: Dialog.Yes | Dialog.No
        onAccepted: { if (!root.demo) { if (restart) sddm.reboot(); else sddm.powerOff() } }
    }
    function submit() {
        if (demo) { message="Preview only"; return }
        if (pending || !user.text || sessions.currentIndex < 0 || !sessions.count) return
        pending=true
        sddm.login(user.text,pass.text,sessions.currentIndex)
        pass.clear()
    }
    Connections {
        target: root.demo ? null : sddm
        function onLoginFailed() { root.pending=false; root.message="Sign-in failed. Try again."; pass.clear(); pass.forceActiveFocus() }
    }
    Component.onCompleted: {
        if (!root.demo) {
            const savedIndex = root.names.indexOf(
                paletteSettings.savedPalette
            )

            if (savedIndex >= 0)
                root.choice = savedIndex
        }

        if (user.text)
            pass.forceActiveFocus()
        else
            user.forceActiveFocus()
    }
}
