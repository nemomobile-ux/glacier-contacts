import QtQuick 2.6
import Nemo.DBus 2.0

DBusInterface {
    id: messagesInterface
    service: "org.nemomobile.qmlmessages"
    path: "/"
    iface: "org.nemomobile.qmlmessages"

    // Opens the conversation with the number, or a new one
    function startSMS(phoneNumber) {
        messagesInterface.call('startSMS', [phoneNumber])
    }
}

