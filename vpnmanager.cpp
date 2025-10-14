#include "vpnmanager.h"

VpnManager::VpnManager(QObject *parent)
    : QObject{parent}
{}

bool VpnManager::connected() const
{
    return m_connected;
}

void VpnManager::setConnected(bool newConnected)
{
    if (m_connected == newConnected)
        return;
    m_connected = newConnected;
    emit connectedChanged();
}
