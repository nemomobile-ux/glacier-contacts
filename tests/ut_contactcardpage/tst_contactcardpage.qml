import QtQuick
import QtTest
import org.nemomobile.contacts
import org.nemomobile.voicecall
import "../../src/qml/pages"

// Runs with the stand-ins of the contacts and voicecall libraries in the imports folders. urlLog (main.cpp) gets the
// links of Qt.openUrlExternally.
Item {
    id: root
    width: 400
    height: 800

    // Replaces the application window
    Item {
        id: app
        property int saves: 0
        property var contactListModel: ({ savePerson: () => app.saves++ })
        function pop() { }
        function push() { }
    }

    Component {
        id: personComponent
        Person {}
    }

    Component {
        id: pageComponent
        ContactCardPage { anchors.fill: parent }
    }

    TestCase {
        name: "ContactCardPage"
        when: windowShown

        // The favorite button has the active color while the contact is a favorite
        function test_favoriteActive() {
            const person = createTemporaryObject(personComponent, root, { firstName: "Anna" })
            const page = createTemporaryObject(pageComponent, root, { contact: person })
            const button = page.headerTools.tools[2]
            compare(String(button.iconSource), "image://theme/bookmark-o")
            compare(button.active, false)
            button.clicked()
            compare(person.favorite, true)
            compare(button.active, true)
            compare(app.saves, 1)
            button.clicked()
            compare(button.active, false)
        }

        // The first visible row with this label
        function findRow(item, label) {
            if (item.label === label && item.visible) {
                return item
            }
            for (let i = 0; i < item.children.length; i++) {
                const row = findRow(item.children[i], label)
                if (row) {
                    return row
                }
            }
            return null
        }

        function createCard(details) {
            VoiceCallLog.dials = []
            const person = createTemporaryObject(personComponent, root, details)
            return createTemporaryObject(pageComponent, root, { contact: person })
        }

        // The SMS row opens an sms: link, which glacier-messages opens; spaces are not allowed in the link
        function test_sms() {
            const page = createCard({ firstName: "Anna", phoneDetails: [{ number: "+420 777 123 456" }] })
            const count = urlLog.urls.length
            findRow(page, "SMS").clicked()
            compare(urlLog.urls.length, count + 1)
            compare(urlLog.urls[count], "sms:+420777123456")
        }

        // With a modem the call row calls; the dialer shows the call by itself
        function test_callWithModem() {
            VoiceCallLog.defaultProviderId = "ofono/ril_0"
            const page = createCard({ firstName: "Anna", phoneDetails: [{ number: "+420777123456" }] })
            const count = urlLog.urls.length
            findRow(page, "Call").clicked()
            VoiceCallLog.defaultProviderId = ""
            compare(VoiceCallLog.dials, [["ofono/ril_0", "+420777123456"]])
            compare(urlLog.urls.length, count)
        }

        // Without a modem the call row opens a tel: link: glacier-dialer shows the number on the dial pad
        function test_callWithoutModem() {
            const page = createCard({ firstName: "Anna", phoneDetails: [{ number: "+420 777 123 456" }] })
            const count = urlLog.urls.length
            findRow(page, "Call").clicked()
            compare(VoiceCallLog.dials.length, 0)
            compare(urlLog.urls.length, count + 1)
            compare(urlLog.urls[count], "tel:+420777123456")
        }

        // The web site row opens the link in the browser, also when the address has no scheme
        function test_website_data() {
            return [
                { tag: "with scheme", url: "https://nemomobile.net/", expected: "https://nemomobile.net/" },
                { tag: "without scheme", url: "nemomobile.net", expected: "http://nemomobile.net" },
            ]
        }

        function test_website(data) {
            const page = createCard({ firstName: "Anna", websiteDetails: [{ url: data.url }] })
            const count = urlLog.urls.length
            findRow(page, "Web site").clicked()
            compare(urlLog.urls.length, count + 1)
            compare(urlLog.urls[count], data.expected)
        }
    }
}
