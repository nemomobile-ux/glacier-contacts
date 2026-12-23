/*
 * Copyright (C) 2011-2012 Robin Burchell <robin+mer@viroteck.net>
 * Copyright (C) 2021-2023 Chupligin Sergey <neochapay@gmail.com>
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

import Nemo.Thumbnailer 1.0
import org.nemomobile.contacts 1.0

// The photo of a contact in a circle, or the user icon on a circle of the theme color
Item {
    id: avatarImage
    width: Theme.itemHeightSmall
    height: Theme.itemHeightSmall
    property Person contact
    property string fullSource
    readonly property bool hasPhoto: photo.source.toString() !== "" && photo.status === Image.Ready

    // Empty without a photo: the placeholder shows the user icon
    function compute_avatar_path(path) {
        const url = String(path)
        if ((url === "")
                || (url === "image://theme/user")
                || (url === "image://theme/icon-m-telephony-contact-avatar")) {
            return ""
        }
        if (url.startsWith("image://")) { // don't add thumbnail if already image provider
            return url;
        }
        return "image://nemothumbnail/" + url;
    }

    Rectangle {
        id: placeholder
        anchors.fill: parent
        radius: width / 2
        color: Theme.fillDarkColor
        visible: !avatarImage.hasPhoto

        Image {
            anchors.centerIn: parent
            width: parent.width * 0.6
            height: width
            sourceSize.width: width
            sourceSize.height: height
            source: "image://theme/user?" + Theme.textColor
        }
    }

    // Not shown: the canvas paints it in a circle
    Image {
        id: photo
        anchors.fill: parent
        visible: false
        asynchronous: true
        source: avatarImage.compute_avatar_path(((contact == undefined) || (contact == null) || contact.avatarPath === undefined) ? "" : contact.avatarPath)
        sourceSize.width: width
        sourceSize.height: width
    }

    Canvas {
        id: roundPhoto
        anchors.fill: parent
        visible: avatarImage.hasPhoto
        readonly property url picture: avatarImage.hasPhoto ? photo.source : ""
        onPictureChanged: {
            if (picture.toString() !== "") {
                loadImage(picture, Qt.size(width, height))
            }
            requestPaint()
        }
        onImageLoaded: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const context = getContext("2d")
            context.clearRect(0, 0, width, height)
            if (picture.toString() === "" || !isImageLoaded(picture)) {
                return
            }
            context.save()
            context.beginPath()
            context.arc(width / 2, height / 2, Math.min(width, height) / 2, 0, 2 * Math.PI)
            context.clip()
            // The middle of the photo fills the circle, as Image.PreserveAspectCrop
            const scale = Math.max(width / photo.implicitWidth, height / photo.implicitHeight)
            const photoWidth = photo.implicitWidth * scale
            const photoHeight = photo.implicitHeight * scale
            context.drawImage(picture, (width - photoWidth) / 2, (height - photoHeight) / 2, photoWidth, photoHeight)
            context.restore()
        }
    }
}
