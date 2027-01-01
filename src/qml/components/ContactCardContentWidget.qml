/*
 * Copyright (C) 2011-2012 Robin Burchell <robin+mer@viroteck.net>
 * Copyright (C) 2018-2023 Chupligin Sergey <neochapay@gmail.com>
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

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0
import org.nemomobile.voicecall 1.0

import "addresses.js" as Addresses

Flickable {
    id: detailViewPortrait
    contentWidth: parent.width
    contentHeight: header.height + actionsColumn.height + 2*Theme.itemSpacingMedium
    flickableDirection: Flickable.VerticalFlick
    clip: true

    property Person contact
    property VoiceCallManager callManager

    Item {
        id: header
        height: childrenRect.height
        width: parent.parent.width
        property int shortSize: parent.parent.width > parent.parent.height ? parent.parent.height : parent.parent.width
        ContactAvatarImage {
            id: avatar
            contact: detailViewPage.contact
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: Theme.itemSpacingMedium
            width: parent.shortSize * 0.3
            height: parent.shortSize * 0.3
        }
        Label {
            id: presence;
            anchors.top: avatar.bottom
            anchors.left: parent.left
            anchors.right: contactDetails.left
            anchors.margins: Theme.itemSpacingSmall
            text: presenceToString(detailViewPage.contact.globalPresenceState)
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeTiny
            function presenceToString(s) {
                switch (s) {
                case Person.PresenceAvailable: return qsTr("Available");
                case Person.PresenceBusy: return qsTr("Busy");
                case Person.PresenceAway: return qsTr("Away");
                case Person.PresenceExtendedAway: return qsTr("Extended Away");
                case Person.PresenceOffline: return qsTr("Offline");
                case Person.PresenceHidden:
                case Person.PresenceUnknown:
                default:
                    return "";
                }
            }
        }

        Column {

            id: contactDetails
            anchors.top: parent.top;
            anchors.left: avatar.right
            anchors.right: parent.right
            anchors.margins: Theme.itemSpacingMedium

            Label {
                text: contact.displayLabel
                font.pixelSize: Theme.fontSizeLarge
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
            }

            Repeater {
                model: contact.nicknameDetails.length
                Label {
                    text: contact.nicknameDetails[index].nickname.trim()
                    anchors.left: parent.left;
                    anchors.right: parent.right
                    wrapMode:Text.Wrap
                }
            }

            Label {
                text: contact.companyName.trim()
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
                visible: text !== ""
            }
            Label {
                text: contact.title.trim()
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
                visible: text !== ""
            }
            Label {
                text: contact.role.trim()
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
                visible: text !== ""
            }
            Label {
                text: contact.department.trim()
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
                visible: text !== ""
            }

            Label {
                text: (contact.addressDetails.length > 0) ? Addresses.toLines(contact.addressDetails[0].address) : ""
                anchors.left: parent.left;
                anchors.right: parent.right
                wrapMode:Text.Wrap
                visible: text !== ""
            }
        }
    }

    Column {
        id: actionsColumn
        anchors {
            top:  header.bottom
            left: parent.left
            right: parent.right
            topMargin: Theme.itemSpacingMedium
        }

        Repeater {
            model: contact.phoneDetails.length

            ListViewItemWithActions {
                id: callAction
                height: Theme.itemHeightLarge
                label: qsTr("Call")
                description: contact.phoneDetails[index].number
                icon:  "image://theme/phone"
                onClicked: {
                    // Without a modem nothing can call: the tel: link puts the number on the dial pad of the dialer
                    if (callManager.defaultProviderId === "") {
                        Qt.openUrlExternally("tel:" + contact.phoneDetails[index].number.replace(/\s/g, ""))
                    } else {
                        callManager.dial(callManager.defaultProviderId, contact.phoneDetails[index].number)
                    }
                }
            }

        }
        Repeater {
            model: contact.phoneDetails.length
            ListViewItemWithActions {
                id: smsAction
                height: Theme.itemHeightLarge
                label: qsTr("SMS")
                description: contact.phoneDetails[index].number
                icon:  "image://theme/sms"
                onClicked: {
                    // The messages app opens the conversation with the number, or a new one
                    Qt.openUrlExternally("sms:" + contact.phoneDetails[index].number.replace(/\s/g, ""))
                }
            }


        }

        Repeater {
            model: contact.emailDetails.length;
            ListViewItemWithActions {
                label: qsTr("Mail")
                description: contact.emailDetails[index].address
                icon: "image://theme/envelope"
                onClicked: {
                    console.log("TODO: integrate with mail client: " + JSON.stringify(contact.emailDetails[index]))
                }

            }
        }

        Repeater {
            model: contact.websiteDetails.length;
            ListViewItemWithActions {
                label: qsTr("Web site")
                description: contact.websiteDetails[index].url
                icon: "image://theme/globe"
                onClicked: {
                    var url = String(contact.websiteDetails[index].url)
                    // "example.com" would open as a file next to this QML file
                    if (url.indexOf("://") < 0) {
                        url = "http://" + url
                    }
                    Qt.openUrlExternally(url);
                }

            }
        }


        ListViewItemWithActions {
            visible: !isNaN(contact.birthday)
            label: qsTr("Birthday")
            description: contact.birthday.toLocaleDateString()
            icon: "image://theme/birthday-cake"
            onClicked: {
                console.log("TODO: integrate with calendar " + contact.birthday)
            }
        }

        Repeater {
            model: contact.anniversaryDetails.length;
            ListViewItemWithActions {
                label: anniversarySubTypeToString(contact.anniversaryDetails[index].subType)
                description: contact.anniversaryDetails[index].originalDate.toLocaleDateString()
                icon: "image://theme/calendar"
                onClicked: {
                    console.log("TODO: integrate with calendar " + JSON.stringify(contact.anniversaryDetails[index]))
                }

            }
        }

        Repeater {
            model: contact.accountDetails.length;
            ListViewItemWithActions {
                label: contact.accountDetails[index].accountUri
                description: contact.accountDetails[index].accountDisplayName
                icon: (contact.accountDetails[index].accountIconPath !== undefined) ? contact.accountDetails[index].accountIconPath : "image://theme/user-circle"
                onClicked: {
                    console.log("TODO: integrate with accounts " + JSON.stringify(contact.accountDetails[index]))
                }

            }
        }

        Repeater {
            model: contact.noteDetails.length;
            Label {
                text: contact.noteDetails[index].note
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Theme.itemSpacingLarge
                anchors.rightMargin: Theme.itemSpacingLarge
                wrapMode: Text.WordWrap
                font.pixelSize: Theme.fontSizeTiny
            }
        }


//        ListViewItemWithActions {
//            icon: "image://theme/address-book-o";
//            label: qsTr("Address book")
//            description: contact.addressBook.name
//            showNext: false;
//        }


    }

    function anniversarySubTypeToString(subtype) {
        switch (subtype) {
        case Person.AnniversarySubTypeEmployment: return qsTr("Employment");
        case Person.AnniversarySubTypeEngagement: return qsTr("Engagement");
        case Person.AnniversarySubTypeHouse:      return qsTr("House");
        case Person.AnniversarySubTypeMemorial:   return qsTr("Memorial");
        case Person.AnniversarySubTypeWedding:    return qsTr("Wedding");
        }
        return qsTr("Anniversary");
    }

}

