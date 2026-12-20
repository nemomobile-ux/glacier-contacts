pragma Singleton
import QtQuick

// The provider of the stand-in VoiceCallManager and its calls
QtObject {
    property string defaultProviderId
    property var dials: []
}
