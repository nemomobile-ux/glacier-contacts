import QtQuick
import Nemo.DBus 2.0

DBusInterface {
    id: dialerInterface
    service: "org.glacier.voicecall.ui"
    path: "/"
    iface: "org.glacier.voicecall.ui"

    // Opens glacier-dialer with the number on the dial pad
    function showDialPad(number) {
        dialerInterface.call('showDialPad', [number])
    }
}
