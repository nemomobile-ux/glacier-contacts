import QtQuick

// The properties of the real type that the card page uses; dial() writes into VoiceCallLog
QtObject {
    property string defaultProviderId: VoiceCallLog.defaultProviderId

    function dial(providerId, number) {
        VoiceCallLog.dials = VoiceCallLog.dials.concat([[providerId, number]])
    }
}
