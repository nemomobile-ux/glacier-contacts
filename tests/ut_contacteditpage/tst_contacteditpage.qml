import QtQuick
import QtTest
import org.nemomobile.contacts
import "../../src/qml/pages"
import "../../src/qml/components/addresses.js" as Addresses
import "../../src/qml/components/dates.js" as Dates

// Runs with the stand-ins of the contacts library in imports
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

        // The contact keeps its own copy of the photo (issue 64)
        function test_photoIsCopied() {
            const page = open({ firstName: "Anna", avatarPath: testPhoto })
            page.saveContact()
            compare(app.saves, 1)
            verify(String(page.contact.avatarPath).startsWith(testAvatarDirectory + "/"), page.contact.avatarPath)
        }

        // In landscape the photo takes a third of the height, not of the width
        function test_avatarSize_data() {
            return [
                { tag: "portrait", width: 400, height: 800 },
                { tag: "landscape", width: 800, height: 400 }
            ]
        }
        function test_avatarSize(data) {
            const page = open({ firstName: "Anna" })
            page.anchors.fill = undefined
            page.width = data.width
            page.height = data.height
            const avatar = findChild(page, "avatarButton")
            fuzzyCompare(avatar.width, Math.min(data.width, data.height) / 3, 1)
            compare(avatar.height, avatar.width)
        }

        // A new contact for a number of the call log (DBusAdaptor::createContact)
        function test_newContactWithNumber() {
            const page = createTemporaryObject(pageComponent, root, { add: true, phoneNumber: "+420777123456" })
            verify(findChild(page, "save").enabled)
            page.saveContact()
            compare(app.saves, 1)
            compare(page.contact.phoneDetails[0].number, "+420777123456")
        }

        function test_spaceAroundButtons() {
            const page = open({ firstName: "Anna" })
            const save = findChild(page, "save")
            const cancel = findChild(page, "cancel")
            // Row moves its children before the next frame
            tryVerify(() => cancel.x > save.x + save.width)
            const left = save.mapToItem(page, 0, 0).x
            const right = cancel.mapToItem(page, cancel.width, 0).x
            verify(left > 0)
            compare(cancel.width, save.width)
            fuzzyCompare(page.width - right, left, 0.01)
        }

        function phonePage() {
            return open({
                firstName: "Anna",
                phoneDetails: [
                    { type: Person.PhoneNumberType, number: "111", label: 2, subTypes: [5], index: 0 },
                    { type: Person.PhoneNumberType, number: "222", label: 1, subTypes: [6], index: 1 }
                ]
            })
        }

        // The label and the kind of a number stay, also when the number changes or another one is removed
        function test_phoneKindStays() {
            const page = phonePage()
            const phones = findChild(page, "phoneRepeater")
            phones.model.setProperty(1, "data", "333")
            phones.model.setProperty(2, "data", "444")
            page.saveContact()
            const saved = page.contact.phoneDetails.filter(detail => detail.number !== "")
            compare(saved.map(detail => detail.number), ["111", "333", "444"])
            compare(saved.map(detail => detail.label), [2, 1, Person.NoLabel])
            compare(saved.map(detail => detail.index), [0, 1, -1])
            compare(saved[1].subTypes[0], 6)
            compare(saved[2].type, Person.PhoneNumberType)
        }

        function test_saveIsEnabledAfterAChange() {
            const page = phonePage()
            const phones = findChild(page, "phoneRepeater")
            const save = findChild(page, "save")
            compare(save.enabled, false)
            const field = phones.itemAt(0).children[0]
            field.text = "999"
            compare(save.enabled, true)
            field.text = "111"
            compare(save.enabled, false)
            phones.removeRow(0)
            compare(save.enabled, true)
            page.saveContact()
            compare(page.contact.phoneDetails[0].index, 1)
            compare(page.contact.phoneDetails[0].label, 1)
        }

        function test_addresses_data() {
            return [
                { tag: "complete", lines: "1 Main St\nBrno\nMoravia\n60200\nCzechia\nBox 1" },
                { tag: "gaps", lines: "1 Main St\nBrno\n\n60200\nCzechia\n" },
                { tag: "street", lines: "1 Main St, floor 2\n\n\n\n\n" },
                { tag: "empty", lines: "\n\n\n\n\n" }
            ]
        }
        function test_addresses(data) {
            compare(Addresses.fromText(Addresses.toText(data.lines)), data.lines)
        }

        // The library drops an address that has not exactly six lines
        function test_otherChangeKeepsAddress() {
            const address = "1 Main St\nBrno\n\n60200\nCzechia\n"
            const page = open({
                firstName: "Anna",
                addressDetails: [{ type: Person.AddressType, address: address, label: 1, index: 0 }]
            })
            const addresses = findChild(page, "addressDetailsRepeater")
            compare(addresses.itemAt(0).children[0].text, "1 Main St; Brno; ; 60200; Czechia")
            page.saveContact()
            compare(page.contact.addressDetails[0].address, address)
            compare(page.contact.addressDetails[0].label, 1)
        }

        function test_nicknameEnablesSave() {
            const page = open({ firstName: "Anna" })
            findChild(page, "nicknameDetailsRepeater").itemAt(0).children[0].text = "Annie"
            compare(findChild(page, "save").enabled, true)
        }

        // The keyboard fits the field: dial pad for phone numbers, @ for email, / for web sites
        function test_inputMethodHints_data() {
            return [
                { tag: "phone", list: "phoneRepeater", hints: Qt.ImhDialableCharactersOnly },
                { tag: "email", list: "emailRepeater", hints: Qt.ImhEmailCharactersOnly },
                { tag: "web site", list: "websiteRepeater", hints: Qt.ImhUrlCharactersOnly },
                { tag: "nickname", list: "nicknameDetailsRepeater", hints: Qt.ImhNone }
            ]
        }
        function test_inputMethodHints(data) {
            const page = phonePage()
            const list = findChild(page, data.list)
            for (let i = 0; i < list.count; ++i) {
                compare(list.itemAt(i).children[0].inputMethodHints, data.hints)
            }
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
