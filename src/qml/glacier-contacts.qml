/*
 * Copyright 2011 Intel Corporation.
 * Copyright (C) 2017-2023 Chupligin Sergey <neochapay@gmail.com>
 *
 * This program is licensed under the terms and conditions of the
 * Apache License, version 2.0.  The full text of the Apache License is at 	
 * http://www.apache.org/licenses/LICENSE-2.0
 */

import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import org.nemomobile.contacts 1.0

import "pages"

ApplicationWindow {
    id: app

    property variant accountItem

    initialPage: Component { ContactListPage {} }

    property PeopleModel contactListModel: PeopleModel {

// for testing purposes
//        Component.onCompleted: {
//            importContacts("../test/example.vcf")
//        }
        onPopulatedChanged: {
            if (app.contactListModel.populated && app.pendingContactId) {
                app.showContact(app.pendingContactId)
            }
        }
    }

    // A contact asked for before the model knows it
    property int pendingContactId: 0

    // DBusAdaptor calls these
    function showContact(contactId) {
        if (!contactListModel.populated) {
            pendingContactId = contactId
            return
        }
        pendingContactId = 0
        const person = contactListModel.personById(contactId)
        if (!person) {
            console.warn("No contact with the id", contactId)
            return
        }
        app.push(Qt.resolvedUrl("pages/ContactCardPage.qml"), { contact: person })
    }

    function createContact(phoneNumber) {
        app.push(Qt.resolvedUrl("pages/ContactEditPage.qml"), { add: true, phoneNumber: phoneNumber })
    }
}

