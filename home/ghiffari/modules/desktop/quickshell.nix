{ pkgs, ... }:

{
  home.packages = [ pkgs.quickshell ];

  # Main Quickshell entrypoint
  home.file.".config/quickshell/shell.qml".text = ''
    import Quickshell
    import QtQuick

    ShellRoot {
        TopBar {}
        Dock {}
    }
  '';
  home.file.".config/quickshell/DynamicIsland.qml".text = ''
    import Quickshell
    import Quickshell.Services.Mpris
    import Quickshell.Services.Pipewire
    import QtQuick
    import QtQuick.Layouts

    Item {
        id: root
        property real expandedWidth: Math.min(360, Math.max(280, Quickshell.screens[0].width - 32))
        property bool expanded: false
        property bool lockedOpen: false
        property var sinkNode: Pipewire.defaultAudioSink
        property var sourceNode: Pipewire.defaultAudioSource
        property var indicatorNode: null
        property string indicatorKind: ""
        property bool indicatorMuted: false
        property int indicatorLevel: 0
        readonly property var mediaPlayer: {
            const players = Mpris.players.values;
            for (let i = 0; i < players.length; ++i) {
                if (players[i].isPlaying) return players[i];
            }
            return players.length > 0 ? players[0] : null;
        }
        implicitWidth: capsule.width
        implicitHeight: capsule.height

        PwObjectTracker {
            objects: [root.sinkNode, root.sourceNode]
        }
        Component.onCompleted: {
            if (mediaPlayer && mediaPlayer.isPlaying) showTemporarily();
        }

        function showTemporarily() {
            if (!lockedOpen) expanded = true;
            retractTimer.restart();
        }

        function toggleExpanded() {
            lockedOpen = !lockedOpen;
            expanded = lockedOpen || (mediaPlayer && mediaPlayer.isPlaying) || indicatorKind !== "";
            if (lockedOpen) retractTimer.stop();
            else retractTimer.restart();
        }

        function showAudioIndicator(node, kind) {
            if (!Pipewire.ready || !node || !node.audio) return;
            indicatorNode = node;
            indicatorKind = kind;
            indicatorMuted = node.audio.muted;
            indicatorLevel = Math.round(node.audio.volume * 100);
            showTemporarily();
        }

        Timer {
            id: clockTimer
            interval: 60000
            running: true
            repeat: true
            onTriggered: clockLabel.text = Qt.formatDateTime(new Date(), "ddd d MMM  HH:mm")
        }

        Timer {
            id: retractTimer
            interval: 4200
            repeat: false
            onTriggered: {
                if (root.lockedOpen) return;
                root.indicatorNode = null;
                root.indicatorKind = "";
                if (!(root.mediaPlayer && root.mediaPlayer.isPlaying)) root.expanded = false;
            }
        }

        Timer {
            id: positionTimer
            interval: 1000
            repeat: true
            running: root.expanded && root.mediaPlayer !== null && root.mediaPlayer.isPlaying
                     && root.mediaPlayer.positionSupported && root.mediaPlayer.lengthSupported
            onTriggered: root.mediaPlayer.positionChanged()
        }

        Connections {
            target: Mpris.players
            function onObjectInsertedPost(player) {
                if (player.isPlaying) root.showTemporarily();
            }
        }

        Connections {
            target: root.mediaPlayer
            function onTrackChanged() { root.showTemporarily(); }
            function onIsPlayingChanged() {
                if (!root.mediaPlayer) return;
                if (root.mediaPlayer.isPlaying) root.showTemporarily();
                else root.retractTimer.restart();
            }
        }

        Connections {
            target: root.sinkNode ? root.sinkNode.audio : null
            function onVolumeChanged() { root.showAudioIndicator(root.sinkNode, "Output"); }
            function onMutedChanged() { root.showAudioIndicator(root.sinkNode, "Output"); }
        }

        Connections {
            target: root.sourceNode ? root.sourceNode.audio : null
            function onVolumeChanged() { root.showAudioIndicator(root.sourceNode, "Microphone"); }
            function onMutedChanged() { root.showAudioIndicator(root.sourceNode, "Microphone"); }
        }

        Rectangle {
            id: capsule
            anchors.centerIn: parent
            width: root.expanded ? root.expandedWidth : clockLabel.implicitWidth + 24
            height: root.expanded ? 62 : 24
            radius: height / 2
            color: "#c0181a22"
            border.color: "#35ffffff"
            border.width: 1

            Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleExpanded()
            }

            Text {
                id: clockLabel
                anchors.centerIn: parent
                color: "white"
                font.pixelSize: 12
                font.bold: true
                font.family: "JetBrainsMono Nerd Font"
                text: Qt.formatDateTime(new Date(), "ddd d MMM  HH:mm")
                opacity: root.expanded && (root.mediaPlayer !== null || root.indicatorKind !== "") ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 8
                opacity: root.expanded ? 1 : 0
                enabled: root.expanded
                Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: root.indicatorKind === "" && root.mediaPlayer !== null

                    Rectangle {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        radius: 8
                        color: "#28ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: "♫"
                            color: "white"
                            font.pixelSize: 18
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text {
                            Layout.fillWidth: true
                            text: root.mediaPlayer ? (root.mediaPlayer.trackTitle || "Unknown Title") : ""
                            color: "white"
                            font.pixelSize: 11
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.mediaPlayer ? (root.mediaPlayer.trackArtist || "Unknown Artist") : ""
                            color: "#b8ffffff"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 2
                            radius: 1
                            color: "#40ffffff"
                            visible: root.mediaPlayer !== null && root.mediaPlayer.positionSupported
                                     && root.mediaPlayer.lengthSupported && root.mediaPlayer.length > 0
                            Rectangle {
                                width: parent.width * (root.mediaPlayer && root.mediaPlayer.length > 0
                                                       ? Math.min(1, root.mediaPlayer.position / root.mediaPlayer.length) : 0)
                                height: parent.height
                                radius: 1
                                color: "white"
                            }
                        }
                    }

                    Repeater {
                        model: root.mediaPlayer === null ? [] : [
                            { icon: "‹", enabled: root.mediaPlayer.canGoPrevious, action: "previous" },
                            { icon: root.mediaPlayer.isPlaying ? "Ⅱ" : "▶",
                              enabled: root.mediaPlayer.canTogglePlaying, action: "toggle" },
                            { icon: "›", enabled: root.mediaPlayer.canGoNext, action: "next" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 30
                            radius: 8
                            color: mediaButton.containsMouse ? "#38ffffff" : "transparent"
                            opacity: modelData.enabled ? 1 : 0.35
                            Text {
                                anchors.centerIn: parent
                                text: modelData.icon
                                color: "white"
                                font.pixelSize: 17
                            }
                            MouseArea {
                                id: mediaButton
                                anchors.fill: parent
                                enabled: modelData.enabled
                                hoverEnabled: true
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (!root.mediaPlayer) return;
                                    if (modelData.action === "previous" && root.mediaPlayer.canGoPrevious)
                                        root.mediaPlayer.previous();
                                    else if (modelData.action === "toggle" && root.mediaPlayer.canTogglePlaying)
                                        root.mediaPlayer.togglePlaying();
                                    else if (modelData.action === "next" && root.mediaPlayer.canGoNext)
                                        root.mediaPlayer.next();
                                    root.showTemporarily();
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: root.indicatorKind !== ""
                    spacing: 6
                    Text {
                        text: root.indicatorKind === "Microphone" ? "🎙" : "◖"
                        color: "white"
                        font.pixelSize: 12
                    }
                    Text {
                        text: root.indicatorMuted ? root.indicatorKind + " muted"
                                                  : root.indicatorKind + " " + root.indicatorLevel + "%"
                        color: "#d8ffffff"
                        font.pixelSize: 10
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        radius: 7
                        color: audioSettings.containsMouse ? "#38ffffff" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "⚙"
                            color: "white"
                            font.pixelSize: 14
                        }
                        MouseArea {
                            id: audioSettings
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["pavucontrol"])
                        }
                    }
                }
            }
        }
    }
  '';


  # Modern macOS-style Top Bar (pill shape with frosted glass blur)
  home.file.".config/quickshell/TopBar.qml".text = ''
    import Quickshell
    import Quickshell.Widgets
    import QtQuick
    import QtQuick.Layouts

    PanelWindow {
        id: topBarWindow
        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 38
        color: "transparent"

        Rectangle {
            id: barBackground
            anchors.fill: parent
            anchors.topMargin: 4
            anchors.bottomMargin: 2
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            radius: 12
            color: "#b816181e"
            border.color: "#28ffffff"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                // Left: Apple / OS Menu
                RowLayout {
                    spacing: 8
                    Rectangle {
                        width: 24
                        height: 24
                        radius: 6
                        color: appleMa.containsMouse ? "#30ffffff" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: ""
                            color: "white"
                            font.pixelSize: 15
                        }
                        MouseArea {
                            id: appleMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: menuPopup.visible = !menuPopup.visible
                        }
                    }

                    Text {
                        text: "GhiffariOS"
                        color: "white"
                        font.bold: true
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        text: "File"
                        color: "#a0ffffff"
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        text: "Edit"
                        color: "#a0ffffff"
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        text: "View"
                        color: "#a0ffffff"
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }
                }

                Item { Layout.fillWidth: true; Layout.preferredWidth: 0 }

                // Center: Dynamic Island replaces the standalone clock pill.
                DynamicIsland {
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: implicitHeight
                }

                Item { Layout.fillWidth: true; Layout.preferredWidth: 0 }

                // Right: Status / Controls Pill
                RowLayout {
                    spacing: 10

                    Rectangle {
                        implicitWidth: 26
                        implicitHeight: 24
                        radius: 6
                        color: volMa.containsMouse ? "#30ffffff" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰕾"
                            color: "white"
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            id: volMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["pavucontrol"])
                        }
                    }

                    Rectangle {
                        implicitWidth: 26
                        implicitHeight: 24
                        radius: 6
                        color: netMa.containsMouse ? "#30ffffff" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰤨"
                            color: "white"
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            id: netMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                        }
                    }

                    Rectangle {
                        implicitWidth: 26
                        implicitHeight: 24
                        radius: 6
                        color: pwrMa.containsMouse ? "#40ff5555" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "⏻"
                            color: "#ff6666"
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            id: pwrMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: menuPopup.visible = !menuPopup.visible
                        }
                    }
                }
            }
        }

        // Dropdown Apple Menu
        Rectangle {
            id: menuPopup
            visible: false
            x: 12
            y: 38
            width: 180
            height: menuCol.implicitHeight + 16
            radius: 12
            color: "#d81a1c24"
            border.color: "#35ffffff"
            border.width: 1

            ColumnLayout {
                id: menuCol
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 6
                    color: mi1.containsMouse ? "#35ffffff" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "About GhiffariOS"
                        color: "white"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: mi1
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            menuPopup.visible = false;
                            Quickshell.execDetached(["kinfocenter"]);
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: "#25ffffff"
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 6
                    color: mi2.containsMouse ? "#35ffffff" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "System Settings..."
                        color: "white"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: mi2
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            menuPopup.visible = false;
                            Quickshell.execDetached(["systemsettings"]);
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: "#25ffffff"
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 6
                    color: mi3.containsMouse ? "#35ffffff" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "Lock Screen"
                        color: "white"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: mi3
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            menuPopup.visible = false;
                            Quickshell.execDetached(["loginctl", "lock-session"]);
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 6
                    color: mi4.containsMouse ? "#35ffffff" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "Restart..."
                        color: "white"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: mi4
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            menuPopup.visible = false;
                            Quickshell.execDetached(["systemctl", "reboot"]);
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 6
                    color: mi5.containsMouse ? "#35ffffff" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "Shut Down..."
                        color: "white"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: mi5
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            menuPopup.visible = false;
                            Quickshell.execDetached(["systemctl", "poweroff"]);
                        }
                    }
                }
            }
        }
    }
  '';

  # Modern macOS Floating Dock (smooth hover scale, indicator dots, glass pill)
  home.file.".config/quickshell/Dock.qml".text = ''
    import Quickshell
    import Quickshell.Widgets
    import QtQuick
    import QtQuick.Layouts

    PanelWindow {
        id: dockWindow
        anchors.bottom: true
        implicitWidth: dockCard.implicitWidth + 24
        implicitHeight: 74
        color: "transparent"

        margins.bottom: 10

        Rectangle {
            id: dockCard
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            implicitWidth: dockRow.implicitWidth + 24
            implicitHeight: 62
            radius: 20
            color: "#c0181a22"
            border.color: "#30ffffff"
            border.width: 1

            RowLayout {
                id: dockRow
                anchors.centerIn: parent
                spacing: 12

                Repeater {
                    model: [
                        { name: "Finder", icon: "org.kde.dolphin", cmd: "dolphin" },
                        { name: "Konsole", icon: "org.kde.konsole", cmd: "konsole" },
                        { name: "Kitty", icon: "kitty", cmd: "kitty" },
                        { name: "Kate", icon: "org.kde.kate", cmd: "kate" },
                        { name: "Settings", icon: "systemsettings", cmd: "systemsettings" },
                        { name: "Steam", icon: "steam", cmd: "steam" }
                    ]

                    delegate: Item {
                        id: iconDelegate
                        implicitWidth: 46
                        implicitHeight: 54

                        property bool isHovered: itemMouse.containsMouse

                        // Tooltip
                        Rectangle {
                            id: tooltipPill
                            visible: iconDelegate.isHovered
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: iconContainer.top
                            anchors.bottomMargin: 8
                            implicitWidth: tooltipLabel.implicitWidth + 14
                            implicitHeight: 22
                            radius: 8
                            color: "#e0181820"
                            border.color: "#30ffffff"
                            border.width: 1

                            Text {
                                id: tooltipLabel
                                anchors.centerIn: parent
                                text: modelData.name
                                color: "white"
                                font.pixelSize: 11
                                font.bold: true
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }

                        Item {
                            id: iconContainer
                            anchors.centerIn: parent
                            width: 44
                            height: 44
                            scale: iconDelegate.isHovered ? 1.25 : 1.0
                            y: iconDelegate.isHovered ? -8 : 0

                            Behavior on scale {
                                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                            }
                            Behavior on y {
                                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                            }

                            IconImage {
                                anchors.fill: parent
                                source: Quickshell.iconPath(modelData.icon)
                                backer.sourceSize: Qt.size(48, 48)
                            }
                        }

                        // Bottom indicator dot
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2
                            width: 4
                            height: 4
                            radius: 2
                            color: "#90ffffff"
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Quickshell.execDetached([modelData.cmd]);
                            }
                        }
                    }
                }
            }
        }
    }
  '';
}
