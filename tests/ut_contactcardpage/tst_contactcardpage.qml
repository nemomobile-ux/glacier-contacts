import QtQuick
import QtTest
import org.nemomobile.contacts
import "../../src/qml/pages"

// Runs with the stand-ins of the contacts and voicecall libraries in the imports folders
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
    }
}
