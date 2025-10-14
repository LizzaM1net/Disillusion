#ifndef VPNCONFIGMANAGER_H
#define VPNCONFIGMANAGER_H

#include <QObject>
#include <qqmlintegration.h>

#ifdef __OBJC__
@class NativeVpnManager;
#else
class NativeVpnManager;
#endif

class VpnManager : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    
    Q_PROPERTY(bool connected READ connected WRITE setConnected NOTIFY connectedChanged FINAL)

public:
    explicit VpnManager(QObject *parent = nullptr);
    ~VpnManager() override;

    bool connected() const;
    void setConnected(bool newConnected);
    
public slots:
    void pasteConfig();

signals:
    void connectedChanged();

private:
    bool m_connected = false;

    NativeVpnManager *m_native = nullptr;
};

#endif // VPNCONFIGMANAGER_H
