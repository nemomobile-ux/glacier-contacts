import QtQuick
import QtTest
import Nemo
import org.nemomobile.contacts
import "../../src/qml/api"

// Runs with the stand-in of the contacts library and the photo provider of main.cpp
Item {
    id: root
    width: 400
    height: 400

    Component {
        id: personComponent
        Person {}
    }

    ListModel {
        id: listModel
    }

    ListView {
        id: list
        width: 400
        height: 200
        model: listModel
        delegate: ContactListDelegate { width: list.width }
    }

    Component {
        id: avatarComponent
        ContactAvatarImage {
            width: 100
            height: 100
        }
    }

    TestCase {
        name: "ContactAvatarImage"
        when: windowShown

        function open(avatarPath) {
            const person = createTemporaryObject(personComponent, root, { firstName: "Anna", avatarPath: avatarPath })
            const avatar = createTemporaryObject(avatarComponent, root, { contact: person })
            verify(avatar)
            return avatar
        }

        function isColor(image, x, y, color) {
            return Qt.colorEqual(image.pixel(x, y), color)
        }

        // The photo is in a circle: red in the middle, not in the corners. A wide photo fills the circle too.
        function test_roundPhoto_data() {
            return [
                { tag: "square", photo: "image://photo/100x100" },
                { tag: "wide", photo: "image://photo/300x100" }
            ]
        }
        function test_roundPhoto(data) {
            const avatar = open(data.photo)
            let image
            tryVerify(() => {
                image = grabImage(avatar)
                return isColor(image, 50, 50, "red")
            }, 5000, "the photo is painted")
            verify(isColor(image, 50, 2, "red"), "the top of the circle")
            verify(isColor(image, 2, 50, "red"), "the left of the circle")
            verify(!isColor(image, 2, 2, "red"), "the corner")
            verify(!isColor(image, 97, 97, "red"), "the corner")
        }

        // The list shows the photo as the card does, in a circle
        function test_listPhoto() {
            const person = createTemporaryObject(personComponent, root, { firstName: "Anna",
                                                                             avatarPath: "image://photo/100x100" })
            listModel.append({ person: person })
            let row
            tryVerify(() => {
                row = list.itemAtIndex(0)
                return row !== null
            })
            const avatar = findAvatar(row)
            verify(avatar, "the row shows a ContactAvatarImage")
            tryCompare(avatar, "hasPhoto", true)
            listModel.clear()
        }

        function findAvatar(item) {
            if (item.hasOwnProperty("hasPhoto")) {
                return item
            }
            for (let i = 0; i < item.children.length; i++) {
                const avatar = findAvatar(item.children[i])
                if (avatar) {
                    return avatar
                }
            }
            return null
        }

        // A photo that can't be loaded (a removed file): the placeholder, and the contact keeps its photo
        function test_brokenPhoto() {
            const avatar = open("image://photo/0x0")
            let image
            tryVerify(() => {
                image = grabImage(avatar)
                return isColor(image, 50, 2, Theme.fillDarkColor)
            }, 5000, "the placeholder is painted")
            compare(String(avatar.contact.avatarPath), "image://photo/0x0")
        }

        // Without a photo: a circle of the theme color
        function test_roundPlaceholder() {
            const avatar = open("")
            let image
            tryVerify(() => {
                image = grabImage(avatar)
                return isColor(image, 50, 2, Theme.fillDarkColor)
            }, 5000, "the circle is painted")
            verify(!isColor(image, 2, 2, Theme.fillDarkColor), "the corner")
        }
    }
}
