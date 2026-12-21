import QtQuick

// Writes the method calls into DBusLog instead of calling them
QtObject {
    property string service
    property string path
    property string iface

    function call(method, args) {
        DBusLog.calls = DBusLog.calls.concat([{ service: service, method: method, args: args }])
    }
}
