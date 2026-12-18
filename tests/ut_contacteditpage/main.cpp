/*
 * SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <QImage>
#include <QQmlContext>
#include <QQmlEngine>
#include <QTemporaryDir>
#include <QtQuickTest>

#include "avatarstore.h"

// Gives the page a photo store in a temporary directory and a photo to pick
class Setup : public QObject {
    Q_OBJECT
public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        QString photo = m_dir.filePath("picked.png");
        QImage image(20, 10, QImage::Format_RGB32);
        image.fill(Qt::red);
        image.save(photo);

        QString avatarDirectory = m_dir.filePath("avatars");
        engine->rootContext()->setContextProperty("avatarStore", new AvatarStore(avatarDirectory, engine));
        engine->rootContext()->setContextProperty("testPhoto", QUrl::fromLocalFile(photo));
        engine->rootContext()->setContextProperty("testAvatarDirectory", QUrl::fromLocalFile(avatarDirectory));
    }

private:
    QTemporaryDir m_dir;
};

QUICK_TEST_MAIN_WITH_SETUP(contacteditpage, Setup)

#include "main.moc"
