/*
 * SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
 * SPDX-License-Identifier: BSD-3-Clause
 */

#ifndef AVATARSTORE_H
#define AVATARSTORE_H

#include <QObject>
#include <QUrl>

// Keeps a copy of each contact photo, so the photo stays when the picked file is deleted.
class AvatarStore : public QObject {
    Q_OBJECT
public:
    explicit AvatarStore(const QString& directory, QObject* parent = nullptr);

    // Returns the URL of the copy, or source itself when it is no local file or can't be read.
    Q_INVOKABLE QUrl store(const QUrl& source);

    static const int maximumSize = 1024;

private:
    QString m_directory;
};

#endif // AVATARSTORE_H
