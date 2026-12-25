// SPDX-License-Identifier: BSD-3-Clause

#ifndef DBUSADAPTOR_H
#define DBUSADAPTOR_H

#include <QDBusAbstractAdaptor>
#include <QObject>
#include <QQuickWindow>

// Lets other apps, such as the call log of glacier-dialer, open a contact or a new one
class DBusAdaptor : public QDBusAbstractAdaptor {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.nemomobile.qmlcontacts")

public:
    explicit DBusAdaptor(QQuickWindow* window);

public slots:
    void showContact(int contactId);
    void createContact(const QString& phoneNumber);

private:
    void raiseWindow();

    QQuickWindow* m_window;
};

#endif // DBUSADAPTOR_H
