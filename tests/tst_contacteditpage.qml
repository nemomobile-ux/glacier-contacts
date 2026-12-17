import QtQuick
import QtTest
import org.nemomobile.contacts
import "../src/qml/pages"
import "../src/qml/components/dates.js" as Dates

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -import tests/imports -input tests
Item {
    id: root
    width: 400
    height: 800

    // Replaces the application window
    Item {
        id: app
        property int pops: 0
        property int saves: 0
        property var contactListModel: ({ savePerson: () => app.saves++ })
        function pop() { pops++ }
    }

    Component {
        id: personComponent
        Person {}
    }

    Component {
        id: pageComponent
        ContactEditPage { anchors.fill: parent }
    }

    TestCase {
        name: "ContactEditPage"
        when: windowShown

        function init() {
            app.pops = 0
            app.saves = 0
        }

        function test_dates_data() {
            return [
                { tag: "date", text: "1990-12-31", normal: "1990-12-31" },
                { tag: "short", text: "1990-1-5", normal: "1990-01-05" },
                { tag: "leap day", text: "2000-02-29", normal: "2000-02-29" },
                { tag: "no such day", text: "2001-02-29", normal: "" },
                { tag: "no such month", text: "2001-13-01", normal: "" },
                { tag: "words", text: "Invalid Date", normal: "" },
                { tag: "empty", text: "", normal: "" }
            ]
        }
        function test_dates(data) {
            compare(Dates.toText(Dates.fromText(data.text)), data.normal)
        }

        function open(properties) {
            const person = createTemporaryObject(personComponent, root, properties)
            const page = createTemporaryObject(pageComponent, root, { contact: person })
            verify(page)
            return page
        }

        function test_noBirthday() {
            const page = open({ firstName: "Anna" })
            compare(findChild(page, "birthday").text, "")
            compare(findChild(page, "birthday").edited, false)
            page.saveContact()
            compare(app.saves, 1)
            compare(page.contact.birthday, undefined)
        }

        // Noon, as the contacts library returns a date
        function test_otherChangeKeepsDates() {
            const page = open({
                firstName: "Anna",
                birthday: new Date(1990, 11, 31, 12),
                anniversaryDetails: [{ originalDate: new Date(2010, 4, 6, 12) }]
            })
            compare(findChild(page, "birthday").text, "1990-12-31")
            page.saveContact()
            compare(app.saves, 1)
            compare(Dates.toText(page.contact.birthday), "1990-12-31")
            compare(Dates.toText(page.contact.anniversaryDetails[0].originalDate), "2010-05-06")
        }

        function test_wrongDateIsNotSaved() {
            const page = open({ firstName: "Anna", birthday: new Date(1990, 11, 31, 12) })
            findChild(page, "birthday").text = "31 December"
            page.saveContact()
            compare(app.saves, 0)
            verify(findChild(page, "dateHint").visible)
            compare(Dates.toText(page.contact.birthday), "1990-12-31")
            findChild(page, "birthday").text = "1991-12-31"
            page.saveContact()
            compare(app.saves, 1)
            verify(!findChild(page, "dateHint").visible)
        }
    }
}
