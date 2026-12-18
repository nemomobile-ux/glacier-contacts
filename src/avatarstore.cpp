/*
 * SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "avatarstore.h"

#include <QCryptographicHash>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>

AvatarStore::AvatarStore(const QString& directory, QObject* parent)
    : QObject(parent)
    , m_directory(directory)
{
}

QUrl AvatarStore::store(const QUrl& source)
{
    if (!source.isLocalFile()) {
        return source;
    }
    QString sourcePath = source.toLocalFile();
    if (QFileInfo(sourcePath).absolutePath() == QDir(m_directory).absolutePath()) {
        return source;
    }

    QFile file(sourcePath);
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "Can't read the contact photo" << sourcePath;
        return source;
    }
    QByteArray data = file.readAll();
    file.seek(0);

    QImageReader reader(&file);
    reader.setAutoTransform(true);
    QImage image = reader.read();
    if (image.isNull()) {
        qWarning() << "Can't load the contact photo" << sourcePath << reader.errorString();
        return source;
    }
    if (image.width() > maximumSize || image.height() > maximumSize) {
        image = image.scaled(maximumSize, maximumSize, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    }

    // The same name as the photos that nemo-qml-plugin-contacts imports from a vCard
    QString name = QString::fromLatin1(QCryptographicHash::hash(data, QCryptographicHash::Md5).toHex()) + ".jpg";
    QString targetPath = QDir(m_directory).filePath(name);
    if (!QDir().mkpath(m_directory) || !image.save(targetPath, "JPEG")) {
        qWarning() << "Can't save the contact photo to" << targetPath;
        return source;
    }
    return QUrl::fromLocalFile(targetPath);
}
