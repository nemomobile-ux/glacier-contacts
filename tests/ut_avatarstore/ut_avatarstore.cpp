/*
 * SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <QFile>
#include <QImage>
#include <QRegularExpression>
#include <QTemporaryDir>
#include <QTest>

#include "avatarstore.h"

class UtAvatarStore : public QObject {
    Q_OBJECT
private slots:
    void init();
    void cleanup();
    void copyStaysWhenPhotoIsDeleted();
    void largePhotoIsScaled();
    void smallPhotoKeepsItsSize();
    void samePhotoGivesSameCopy();
    void copyIsNotCopiedAgain();
    void otherUrlsStay_data();
    void otherUrlsStay();

private:
    QString photo(const QString& name, int width, int height);

    QTemporaryDir* m_dir = nullptr;
    QString m_avatars;
};

void UtAvatarStore::init()
{
    m_dir = new QTemporaryDir();
    m_avatars = m_dir->filePath("avatars");
}

void UtAvatarStore::cleanup()
{
    delete m_dir;
    m_dir = nullptr;
}

QString UtAvatarStore::photo(const QString& name, int width, int height)
{
    QString path = m_dir->filePath(name);
    QImage image(width, height, QImage::Format_RGB32);
    image.fill(Qt::blue);
    image.save(path);
    return path;
}

void UtAvatarStore::copyStaysWhenPhotoIsDeleted()
{
    AvatarStore store(m_avatars);
    QString picked = photo("picked.png", 30, 20);

    QUrl copy = store.store(QUrl::fromLocalFile(picked));
    QFile::remove(picked);

    QVERIFY(copy.isLocalFile());
    QCOMPARE(QFileInfo(copy.toLocalFile()).absolutePath(), m_avatars);
    QVERIFY(copy.toLocalFile().endsWith(".jpg"));
    QCOMPARE(QImage(copy.toLocalFile()).size(), QSize(30, 20));
}

void UtAvatarStore::largePhotoIsScaled()
{
    AvatarStore store(m_avatars);
    QUrl copy = store.store(QUrl::fromLocalFile(photo("large.png", 3000, 1500)));
    QCOMPARE(QImage(copy.toLocalFile()).size(), QSize(AvatarStore::maximumSize, AvatarStore::maximumSize / 2));
}

void UtAvatarStore::smallPhotoKeepsItsSize()
{
    AvatarStore store(m_avatars);
    QUrl copy = store.store(QUrl::fromLocalFile(photo("small.png", 500, 1000)));
    QCOMPARE(QImage(copy.toLocalFile()).size(), QSize(500, 1000));
}

void UtAvatarStore::samePhotoGivesSameCopy()
{
    AvatarStore store(m_avatars);
    QUrl source = QUrl::fromLocalFile(photo("picked.png", 30, 20));
    QCOMPARE(store.store(source), store.store(source));
}

void UtAvatarStore::copyIsNotCopiedAgain()
{
    AvatarStore store(m_avatars);
    QUrl copy = store.store(QUrl::fromLocalFile(photo("picked.png", 30, 20)));
    QCOMPARE(store.store(copy), copy);
}

void UtAvatarStore::otherUrlsStay_data()
{
    QTest::addColumn<QUrl>("source");
    QTest::newRow("empty") << QUrl();
    QTest::newRow("theme") << QUrl("image://theme/user");
    QTest::newRow("web") << QUrl("https://example.com/photo.jpg");
    QTest::newRow("missing file") << QUrl::fromLocalFile("/nonexistent/photo.jpg");
}

void UtAvatarStore::otherUrlsStay()
{
    QFETCH(QUrl, source);
    AvatarStore store(m_avatars);
    if (source.isLocalFile()) {
        QTest::ignoreMessage(QtWarningMsg, QRegularExpression("Can't read the contact photo"));
    }
    QCOMPARE(store.store(source), source);
}

QTEST_GUILESS_MAIN(UtAvatarStore)

#include "ut_avatarstore.moc"
