// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtTest
import "../../src/qml/api"

// The model stands in for PeopleModel, which fills itself in the background and then sets populated
Item {
    id: root
    width: 400
    height: 800

    Component {
        id: modelComponent
        ListModel {
            property bool populated: false
        }
    }

    Component {
        id: listComponent
        ContactListWidget {
            anchors.fill: parent
            delegate: Item { width: parent.width; height: 40 }
        }
    }

    TestCase {
        name: "ContactListWidget"
        when: windowShown

        function findByName(item, name) {
            if (item.objectName === name) {
                return item
            }
            for (let i = 0; i < item.children.length; i++) {
                const found = findByName(item.children[i], name)
                if (found) {
                    return found
                }
            }
            return null
        }

        function createList(people) {
            return createTemporaryObject(listComponent, root, { model: people })
        }

        // While the model loads, a spinner shows and not the text of an empty address book
        function test_loading() {
            const list = createList(createTemporaryObject(modelComponent, root))
            tryCompare(findByName(list, "emptyText"), "visible", false)
            tryCompare(findByName(list, "loadingSpinner"), "visible", true)
        }

        // A loaded empty model shows the text
        function test_emptyAfterLoading() {
            const people = createTemporaryObject(modelComponent, root)
            const list = createList(people)
            people.populated = true
            tryCompare(findByName(list, "emptyText"), "visible", true)
            tryCompare(findByName(list, "loadingSpinner"), "visible", false)
        }

        // A loaded model with contacts shows neither
        function test_contacts() {
            const people = createTemporaryObject(modelComponent, root)
            const list = createList(people)
            people.append({ name: "Anna" })
            people.populated = true
            tryCompare(findByName(list, "emptyText"), "visible", false)
            tryCompare(findByName(list, "loadingSpinner"), "visible", false)
        }
    }
}
