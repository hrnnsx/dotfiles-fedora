
import QtQuick
import Quickshell.Services.Mpris
import qs.config

Item {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var activePlayer: {
        const playing =  players.find(player => player.isPlaying)
	const paused = players.find(player => player.playbackState === MprisPlaybackState.Paused)
	return playing ?? paused ?? null
    }

    visible: activePlayer !== null
    implicitWidth: 500
    implicitHeight: contentHeight

    readonly property int contentHeight: 3 * Ascii.ch

    // Track information: fixed right edge at screen center
    Row {
        id: trackInfo
        anchors.right: parent.horizontalCenter
        anchors.rightMargin: Ascii.cw * 1.5
        anchors.verticalCenter: parent.verticalCenter
        spacing: Ascii.cw * 0.5

        AsciiText {
            text: "♫"
            color: Ascii.acc
            anchors.verticalCenter: parent.verticalCenter
        }

        AsciiText {
            text: root.activePlayer?.trackTitle || "Unknown Track"
            color: Ascii.fg
            width: Math.min(implicitWidth, 230)
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // Playback controls: fixed left edge at screen center
    Row {
        anchors.left: parent.horizontalCenter
        anchors.leftMargin: Ascii.cw * 1.5
        anchors.verticalCenter: parent.verticalCenter
        spacing: Ascii.cw

        AsciiText {
            text: "[ ⏪︎ ]"
            color: !root.activePlayer?.canGoPrevious 
		? Ascii.frame 
		: previousMouse.containsMouse ? Ascii.acc : Ascii.dim

            MouseArea {
		id: previousMouse
                anchors.fill: parent
                anchors.margins: -4
		hoverEnabled: true
                onClicked: {
                    if (root.activePlayer?.canGoPrevious)
                        root.activePlayer.previous()
                }
            }
        }

        AsciiText {
            text: root.activePlayer?.isPlaying ? "[ ⏸ ]" : "[ ▶ ]"
            color: !root.activePlayer?.canTogglePlaying 
		? Ascii.frame 
		: playMouse.containsMouse ? Ascii.red : Ascii.acc

            MouseArea {
		id: playMouse
                anchors.fill: parent
                anchors.margins: -4
		hoverEnabled: true
                onClicked: {
                    if (root.activePlayer?.canTogglePlaying)
                        root.activePlayer.togglePlaying()
                }
            }
        }

        AsciiText {
            text: "[ ⏩︎ ] "
            color: !root.activePlayer?.canGoNext 
		? Ascii.frame 
		: nextMouse.containsMouse ? Ascii.acc : Ascii.dim

            MouseArea {
		id: nextMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
		onClicked: {
                    if (root.activePlayer?.canGoNext)
                        root.activePlayer.next()
                }
            }
        }
    }
}
