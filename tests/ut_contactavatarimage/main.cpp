/*
 * SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <QImage>
#include <QQmlEngine>
#include <QQuickImageProvider>
#include <QtQuickTest>

// image://photo/WIDTHxHEIGHT gives a red photo of that size
class PhotoProvider : public QQuickImageProvider {
public:
    PhotoProvider()
        : QQuickImageProvider(QQuickImageProvider::Image)
    {
    }

    QImage requestImage(const QString& id, QSize* size, const QSize& requestedSize) override
    {
        Q_UNUSED(requestedSize)
        QStringList sides = id.split('x');
        QImage image(sides.value(0).toInt(), sides.value(1).toInt(), QImage::Format_RGB32);
        image.fill(Qt::red);
        *size = image.size();
        return image;
    }
};

class Setup : public QObject {
    Q_OBJECT
public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        engine->addImageProvider("photo", new PhotoProvider);
    }
};

QUICK_TEST_MAIN_WITH_SETUP(contactavatarimage, Setup)

#include "main.moc"
