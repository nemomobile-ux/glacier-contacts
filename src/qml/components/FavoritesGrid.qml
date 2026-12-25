// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0

// The favorite contacts as a grid of photos with names; the header of the contact list
Column {
    id: favoritesGrid

    signal contactClicked(Person person)

    readonly property alias count: grid.count

    width: parent ? parent.width : 0

    PeopleModel {
        id: favoritesModel
        filterType: PeopleModel.FilterFavorites
    }

    Label {
        x: Theme.itemSpacingSmall
        height: Theme.itemHeightMedium
        verticalAlignment: Text.AlignVCenter
        text: qsTr("Favorites")
        font.capitalization: Font.AllUppercase
        font.pixelSize: Theme.fontSizeSmall
    }

    GridView {
        id: grid
        width: parent.width
        height: contentHeight
        interactive: false
        model: favoritesModel
        cellWidth: width / Math.max(1, Math.floor(width / Theme.itemWidthSmall))
        cellHeight: Theme.itemHeightHuge + Theme.itemHeightExtraSmall

        delegate: MouseArea {
            id: favoriteItem
            required property Person person
            width: grid.cellWidth
            height: grid.cellHeight
            onClicked: favoritesGrid.contactClicked(person)

            ContactAvatarImage {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                y: Theme.itemSpacingSmall
                width: Theme.itemHeightHuge - Theme.itemSpacingSmall
                height: width
                contact: favoriteItem.person
            }

            Label {
                anchors.top: avatar.bottom
                anchors.topMargin: Theme.itemSpacingExtraSmall
                width: parent.width - Theme.itemSpacingSmall
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: favoriteItem.person.displayLabel
                font.pixelSize: Theme.fontSizeSmall
                color: favoriteItem.pressed ? Theme.accentColor : Theme.textColor
            }
        }
    }
}
