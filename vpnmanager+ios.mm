#include "vpnmanager.h"

#include <QDebug>
#include <QGuiApplication>
#include <QClipboard>

#import <NetworkExtension/NetworkExtension.h>
#import <MihomoKit/MihomoKit.objc.h>

@interface NativeVpnManager : NSObject

- (void)updateTunnelStatus:(NSNotification *)notification;
- (void)setConnected:(bool)connected;
- (bool)isConnected;

@end

@implementation NativeVpnManager {
    VpnManager *m_manager;
    NEVPNStatus m_status;
}

- (instancetype)initWithManager: (VpnManager*)manager {
    NSLog(@"Creating");
    self = [super init];
    if (self) {
        m_manager = manager;
        m_status = NEVPNStatusInvalid;
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                              selector:@selector(updateTunnelStatus:)
                                              name:NEVPNStatusDidChangeNotification
                                              object:nil];

        [NETunnelProviderManager loadAllFromPreferencesWithCompletionHandler:^(NSArray *tunnels, NSError *error) {
            if (tunnels.count > 0) {
                NETunnelProviderManager *tunnel = tunnels.firstObject;
                m_status = tunnel.connection.status;
            }
        }];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:NEVPNStatusDidChangeNotification object:nil];
    [super dealloc];
}

- (void)updateTunnelStatus:(NSNotification *)notification {
    NETunnelProviderSession *session = notification.object;
    m_status = session.status;
    emit m_manager->connectedChanged();
}

- (void)setConnected:(bool)connected {
    [NETunnelProviderManager loadAllFromPreferencesWithCompletionHandler:^(NSArray<NETunnelProviderManager *> *tunnels, NSError *error) {
        if (tunnels.count == 0)
            return;
        
        NETunnelProviderManager *tunnel = tunnels.firstObject;
        if (connected) {
            if (!tunnel.enabled) {
                tunnel.enabled = true;
                [tunnel saveToPreferencesWithCompletionHandler:^(NSError * _Nullable error) {
                    [NETunnelProviderManager loadAllFromPreferencesWithCompletionHandler:^(NSArray<NETunnelProviderManager *> *tunnels, NSError *error) {
                        if (tunnels.count == 0) return;
                        NETunnelProviderManager *tunnel = tunnels.firstObject;
                        [tunnel.connection startVPNTunnelAndReturnError:nullptr];
                    }];
                }];
            } else {
                [tunnel.connection startVPNTunnelAndReturnError:nullptr];
            }
        } else {
            [tunnel.connection stopVPNTunnel];
        }
    }];
}

- (bool)isConnected {
    return m_status == NEVPNStatusConnected;
}

@end

VpnManager::VpnManager(QObject *parent)
    : QObject{parent}
{
    m_native = [[NativeVpnManager alloc] initWithManager:this];
}

VpnManager::~VpnManager() {
    [m_native dealloc];
}

bool VpnManager::connected() const
{
    return [m_native isConnected];
}

void VpnManager::setConnected(bool newConnected)
{
    [m_native setConnected: newConnected];
}

void VpnManager::pasteConfig()
{
    // QClipboard *clipboard = QGuiApplication::clipboard();
    // QString clipboardText = clipboard->text();
    // NSString *rawConfig = clipboardText.toNSString();
    // qDebug() << "Parsing config" << rawConfig;
    // id<MihomoKitConfig> yamlConfig = MihomoKitConvertsV2Ray(rawConfig);
    // NSString *yamlConfig = MihomoKitConvertsV2Ray(rawConfig);
    MihomoKitConvertV2RayVoid();

//    NSString *yamlConfig = MihomoKitConvertsV2Ray(@"");
//    qDebug() << "Parsed config, got" << yamlConfig;
//    return;
//    
//    if (![yamlConfig isValid])
//        return;
//
//    NSLog(@"Config valid");
//    NETunnelProviderManager *tunnel = [[NETunnelProviderManager alloc] init];
//    tunnel.localizedDescription = [yamlConfig name];
//    tunnel.enabled = true;
//
//    NETunnelProviderProtocol *protocol = [[NETunnelProviderProtocol alloc] init];
//    protocol.providerBundleIdentifier = @"com.paris17.disillusion.PacketTunnel";
//    protocol.serverAddress = @"Disillusion";
//    protocol.includeAllNetworks = true;
//    protocol.excludeLocalNetworks = true;
//
//    NSDictionary<NSString *, NSString *> *config = @{
//        @"clashConfig" : [NSString stringWithFormat:@"mixed-port: 7892\n"
//                          "allow-lan: true\n"
//                          "mode: global\n"
//                          "log-level: debug\n"
//                          "\n"
//                          "%@\n", [yamlConfig config]]
//    };
//    protocol.providerConfiguration = config;
//
//    tunnel.protocolConfiguration = protocol;
//
//    NSLog(@"Saving tunnel config");
//    [tunnel saveToPreferencesWithCompletionHandler:^(NSError * _Nullable error) {
//        [NETunnelProviderManager loadAllFromPreferencesWithCompletionHandler:^(NSArray<NETunnelProviderManager *> *tunnels, NSError *error) {
//            if (tunnels.count == 0) return;
//            NETunnelProviderManager *tunnel = tunnels.firstObject;
//            [tunnel.connection startVPNTunnelAndReturnError:nullptr];
//        }];
//    }];
}
