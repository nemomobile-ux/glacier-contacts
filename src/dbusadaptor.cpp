// SPDX-License-Identifier: BSD-3-Clause

#include "dbusadaptor.h"

#include <QDBusConnection>
#include <QDebug>

DBusAdaptor::DBusAdaptor(QQuickWindow* window)
    : QDBusAbstractAdaptor(window)
    , m_window(window)
{
    QDBusConnection sessionBus = QDBusConnection::sessionBus();
    if (!sessionBus.registerObject("/", m_window)) {
        qWarning() << Q_FUNC_INFO << "Cannot register the D-Bus object";
    }
    if (!sessionBus.registerService("org.nemomobile.qmlcontacts")) {
        qWarning() << Q_FUNC_INFO << "Cannot register the D-Bus service";
    }
}

// The id of the contacts library, as in the contactIds of a call log entry
void DBusAdaptor::showContact(int contactId)
{
    QMetaObject::invokeMethod(m_window, "showContact", Q_ARG(QVariant, contactId));
    raiseWindow();
}

void DBusAdaptor::createContact(const QString& phoneNumber)
{
    QMetaObject::invokeMethod(m_window, "createContact", Q_ARG(QVariant, phoneNumber));
    raiseWindow();
}

void DBusAdaptor::raiseWindow()
{
    // show() of a visible window would make a full screen window normal again
    if (!m_window->isVisible()) {
        m_window->show();
    }
    m_window->raise();
    m_window->requestActivate();
}
