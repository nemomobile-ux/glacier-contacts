#include <QDesktopServices>
#include <QQmlContext>
#include <QQmlEngine>
#include <QStringList>
#include <QUrl>
#include <QtQuickTest>

// Takes the links of Qt.openUrlExternally, so that the test opens nothing
class UrlLog : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList urls MEMBER m_urls NOTIFY urlsChanged)

public slots:
    void openUrl(const QUrl& url)
    {
        m_urls.append(url.toString());
        emit urlsChanged();
    }

signals:
    void urlsChanged();

private:
    QStringList m_urls;
};

class Setup : public QObject {
    Q_OBJECT

public:
    ~Setup()
    {
        for (const QString& scheme : schemes) {
            QDesktopServices::unsetUrlHandler(scheme);
        }
    }

public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        for (const QString& scheme : schemes) {
            QDesktopServices::setUrlHandler(scheme, &m_urlLog, "openUrl");
        }
        engine->rootContext()->setContextProperty("urlLog", &m_urlLog);
    }

private:
    const QStringList schemes = { "http", "https", "file", "qrc", "tel", "sms" };
    UrlLog m_urlLog;
};

QUICK_TEST_MAIN_WITH_SETUP(contactcardpage, Setup)

#include "main.moc"
