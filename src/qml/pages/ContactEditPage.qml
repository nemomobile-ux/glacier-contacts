/*
 * Copyright (C) 2012 Jolla Ltd.
 * Copyright (C) 2011-2012 Robin Burchell <robin+mer@viroteck.net>
 * Copyright (C) 2021-2023 Chupligin Sergey <neochapay@gmail.com>
 *
 * You may use this file under the terms of the BSD license as follows:
 *
 * "Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are
 * met:
 *   * Redistributions of source code must retain the above copyright
 *     notice, this list of conditions and the following disclaimer.
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in
 *     the documentation and/or other materials provided with the
 *     distribution.
 *   * Neither the name of Nemo Mobile nor the names of its contributors
 *     may be used to endorse or promote products derived from this
 *     software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE."
 */
import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import org.nemomobile.qmlcontacts 1.0
import org.nemomobile.contacts 1.0

import "../components"
import "../components/addresses.js" as Addresses
import "../components/dates.js" as Dates

Page {
    id: newContactViewPage

    property bool add: false
    // The first phone number of a new contact
    property string phoneNumber

    headerTools:  HeaderToolsLayout {
        id: hTools
        title: add ? qsTr("Add contact") : qsTr("Edit contact")
        showBackButton: true
    }

    property Person contact

    Connections {
        target: contact
        function onContactRemoved() {
            app.pop()
        }
    }

    Component.onCompleted: {
        if(add) {
            contact = newPreson
        }
        if (phoneNumber) {
            phoneRepeater.model.insert(0, { data: phoneNumber, original: -1 })
            phoneRepeater.updateEdited()
        }
    }

    Person {
        id: newPreson
    }

    onContactChanged: {

        data_firstName.text = contact.firstName
        data_middleName.text = contact.middleName
        data_last.text = contact.lastName
        data_avatar.contact = contact
        data_company.text = contact.companyName
        data_title.text = contact.title
        data_role.text = contact.role
        data_department.text = contact.department
        data_birthday.text = Dates.toText(contact.birthday)

        emailRepeater.setModelData(contact.emailDetails)
        phoneRepeater.setModelData(contact.phoneDetails)
        addressDetailsRepeater.setModelData(contact.addressDetails)
        nicknameDetailsRepeater.setModelData(contact.nicknameDetails)
        websiteRepeater.setModelData(contact.websiteDetails)
        anniversaryRepeater.setModelData(contact.anniversaryDetails)
        noteRepeater.setModelData(contact.noteDetails)
    }

    Flickable {
        id: contactsEditPageFlickable
        anchors.fill: parent

        contentHeight: contentItem.childrenRect.height + 2 * Theme.itemSpacingMedium;

        Button {
            id: avatarRect
            objectName: "avatarButton"
            // The shorter side: in landscape the width would make the photo as high as the screen
            width: Math.min(newContactViewPage.width, newContactViewPage.height) / 3
            height: width
            // The placeholder is white, the same as a button
            backgrounded: true

            anchors {
                top: parent.top;
                topMargin: Theme.itemSpacingMedium;
                horizontalCenter: parent.horizontalCenter
            }

            onClicked: {
                var avatarPicker = app.push(Qt.resolvedUrl("../components/AvatarPickerSheet.qml"), { contact: contact })

                avatarPicker.avatarPicked.connect(function(avatar) {
                    data_avatar.contact.avatarPath = avatar
                    app.pop()
                });
            }
            ContactAvatarImage {
                id: data_avatar
                property url originalSource
                property bool edited: fullSource != originalSource
                width: parent.width - Theme.itemSpacingMedium
                height: parent.height - Theme.itemSpacingMedium
                anchors.centerIn: parent
                contact: newContactViewPage.contact
            }
        }

        Column {
            id: contactFields
            spacing: Theme.itemSpacingSmall
            anchors {
                top: avatarRect.bottom;
                left: parent.left
                right: parent.right;
                topMargin: Theme.itemSpacingMedium
                leftMargin: Theme.itemSpacingMedium
                rightMargin: Theme.itemSpacingMedium
            }

            TextField {
                id: data_firstName
                placeholderText: qsTr("First name")
                width: parent.width
                property bool edited: text !== contact.firstName
            }

            TextField {
                id: data_middleName
                placeholderText: qsTr("Middle name")
                width: parent.width
                property bool edited: text !== contact.middleName
            }

            TextField {
                id: data_last
                property bool edited: text !== contact.lastName
                width: parent.width
                placeholderText: qsTr("Last name")
            }

            EditableList {
                id: phoneRepeater
                objectName: "phoneRepeater"
                detailType: Person.PhoneNumberType
                width: parent.width
                editable: "number"
                placeholderText: qsTr("Phones")
                inputMethodHints: Qt.ImhDialableCharactersOnly
            }

            EditableList {
                id: emailRepeater
                objectName: "emailRepeater"
                detailType: Person.EmailAddressType
                editable: "address"
                placeholderText: qsTr("Email address")
                inputMethodHints: Qt.ImhEmailCharactersOnly
                width: parent.width
            }

            EditableList {
                id: websiteRepeater
                objectName: "websiteRepeater"
                detailType: Person.WebsiteType
                editable: "url"
                placeholderText: qsTr("Web site")
                inputMethodHints: Qt.ImhUrlCharactersOnly
                width: parent.width
            }

            TextField {
                id: data_company
                property bool edited: text !== contact.companyName
                width: parent.width
                placeholderText: qsTr("Company")
            }

            TextField {
                id: data_title
                property bool edited: text !== contact.title
                width: parent.width
                placeholderText: qsTr("Title")
            }

            TextField {
                id: data_role
                property bool edited: text !== contact.role
                width: parent.width
                placeholderText: qsTr("Role")
            }

            TextField {
                id: data_department
                property bool edited: text !== contact.department
                width: parent.width
                placeholderText: qsTr("Department")
            }

            EditableList {
                id: nicknameDetailsRepeater
                objectName: "nicknameDetailsRepeater"
                detailType: Person.NicknameType
                editable: "nickname"
                width: parent.width
                placeholderText: qsTr("Nickname")
            }

            EditableList {
                id: addressDetailsRepeater
                objectName: "addressDetailsRepeater"
                detailType: Person.AddressType
                width: parent.width
                editable: "address"
                placeholderText: qsTr("Address") + " (" + qsTr("street; city; region; post code; country") + ")"
                toText: Addresses.toText
                fromText: Addresses.fromText
            }

            TextField {
                id: data_birthday
                objectName: "birthday"
                property bool edited: text !== Dates.toText(contact.birthday)
                width: parent.width
                placeholderText: qsTr("Birthday") + " (1990-12-31)"
            }

            EditableList {
                id: anniversaryRepeater
                objectName: "anniversaryRepeater"
                detailType: Person.AnniversaryType
                editable: "originalDate"
                placeholderText: qsTr("Anniversary") + " (2010-12-31)"
                width: parent.width
                toText: Dates.toText
                fromText: Dates.fromText
            }

            Label {
                id: dateHint
                objectName: "dateHint"
                width: parent.width
                wrapMode: Text.Wrap
                visible: false
                text: qsTr("Write the dates as year-month-day, for example 1990-12-31.")
            }

            EditableList {
                id: noteRepeater
                objectName: "noteRepeater"
                detailType: Person.NoteType
                editable: "note"
                placeholderText: qsTr("Note")
                width: parent.width
            }

        }
        Row {
            anchors{
                top: contactFields.bottom
                topMargin: Theme.itemSpacingMedium
                left: parent.left
                leftMargin: Theme.itemSpacingSmall
                right: parent.right
                rightMargin: Theme.itemSpacingSmall
            }
            spacing: Theme.itemSpacingSmall

            Button{
                id: saveButton
                objectName: "save"
                text: qsTr("Save")
                width: (parent.width - parent.spacing) / 2
                onClicked: saveContact()
                primary: true
                enabled: data_firstName.edited || data_middleName.edited || data_last.edited ||
                         data_company.edited || data_title.edited || data_role.edited || data_department.edited ||
                         data_avatar.edited || addressDetailsRepeater.edited ||  phoneRepeater.edited || emailRepeater.edited ||
                         websiteRepeater.edited || data_birthday.edited || anniversaryRepeater.edited || noteRepeater.edited ||
                         nicknameDetailsRepeater.edited
            }

            Button{
                id: cancelButton
                objectName: "cancel"
                text: qsTr("Cancel")
                width: (parent.width - parent.spacing) / 2
                onClicked: app.pop();
            }
        }
    }

    ScrollDecorator {
        flickable: contactsEditPageFlickable
    }



    // True if all dates can be read; a date that can't be read would be lost
    function checkDates() {
        const texts = anniversaryRepeater.texts().concat(data_birthday.text)
        return texts.every(text => text === "" || Dates.fromText(text) !== undefined)
    }

    function saveContact() {
        dateHint.visible = !checkDates()
        if (dateHint.visible) {
            return
        }

        contact.firstName = data_firstName.text
        contact.middleName = data_middleName.text
        contact.lastName = data_last.text
        contact.companyName = data_company.text
        contact.title = data_title.text
        contact.role = data_role.text
        contact.department = data_department.text
        contact.avatarPath = avatarStore.store(data_avatar.contact.avatarPath)

        contact.birthday = Dates.fromText(data_birthday.text)

        contact.nicknameDetails = nicknameDetailsRepeater.details()
        contact.addressDetails = addressDetailsRepeater.details()
        contact.phoneDetails = phoneRepeater.details()
        contact.emailDetails = emailRepeater.details()
        contact.websiteDetails = websiteRepeater.details()
        contact.anniversaryDetails = anniversaryRepeater.details()
        contact.noteDetails = noteRepeater.details()

        contact.recalculateDisplayLabel()

        // TODO: this isn't asynchronous
        app.contactListModel.savePerson(contact)

        // TODO: revisit
        if (contact.dirty) {
            console.log("[saveContact] Unable to create new contact due to missing info");
        } else {
            console.log("[saveContact] Saved contact")
            app.pop()
        }
    }
}
