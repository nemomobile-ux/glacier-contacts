// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick
import QtTest
import Nemo
import org.nemomobile.contacts
import "../../src/qml/pages"
import "../../src/qml/components"

// Theme icons are white files: the app asks for them in the text color, so they show in a light theme too
Item {
    id: root
    width: 400
    height: 800

    // Replaces the application window
    Item {
        id: app
        property var contactListModel: ({ savePerson: () => {} })
        function pop() {}
    }

    Component {
        id: personComponent
        Person {}
    }

    Component {
        id: pageComponent
        ContactEditPage { anchors.fill: parent }
    }

    Component {
        id: searchBoxComponent
        SearchBox {}
    }

    TestCase {
        name: "ThemeIcons"
        when: windowShown

        // The Image children that show a theme icon of the given name, with or without a color after "?"
        function themeImages(item, name) {
            let images = []
            for (const child of item.children) {
                if (child.source !== undefined && child.source.toString().startsWith("image://theme/" + name)) {
                    images.push(child)
                }
                images = images.concat(themeImages(child, name))
            }
            return images
        }

        function test_editableListButtons() {
            const person = createTemporaryObject(personComponent, root, { firstName: "Anna" })
            const page = createTemporaryObject(pageComponent, root, { contact: person })
            const images = themeImages(page, "plus-circle")
            verify(images.length > 0, "the empty phone and e-mail rows have an add button")
            for (const image of images) {
                compare(image.source.toString(), "image://theme/plus-circle?" + Theme.textColor)
            }
        }

        function test_searchBoxIcons_data() {
            return [
                { tag: "search", name: "search" },
                { tag: "clear", name: "chevron-left" }
            ]
        }
        function test_searchBoxIcons(data) {
            const box = createTemporaryObject(searchBoxComponent, root, { searchText: "a" })
            const images = themeImages(box, data.name)
            compare(images.length, 1)
            compare(images[0].source.toString(), "image://theme/" + data.name + "?" + Theme.textColor)
        }
    }
}
