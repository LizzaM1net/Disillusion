import NetworkExtension
import OSLog
import MihomoKit
import Darwin
import Foundation

enum TunnelError: Error {
    case noClashConfig
}

class PacketTunnelProvider: NEPacketTunnelProvider, MihomoKitPacketFlowProtocol, MihomoKitRealTimeLoggerProtocol {
    func log(_ level: Int, payload: String?) {
        if let payload = payload {
            os_log(.default, "Clash: %{public}s", payload)
        }
    }
    
    func writePacket(_ packet: Data?) {
//        os_log(.default, "Write packet")
        guard let packet = packet else {
            return
        }
        self.packetFlow.writePackets([packet], withProtocols: [AF_INET as NSNumber])
    }
    
    private func readPackets() {
        self.packetFlow.readPackets { packets, _ in
            for packet in packets {
//                os_log(.default, "Read packet")
                MihomoKitReadPacket(packet)
            }
            self.readPackets()
        }
    }
    
    func setSetings(handler: @escaping (Error?) -> Void) {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "240.240.240.240")
        // not sure which is better, 1500 is from net
        settings.mtu = 1500
        settings.ipv4Settings = {
            let settings = NEIPv4Settings(addresses: ["10.0.0.2"], subnetMasks: ["255.255.255.0"])
            settings.includedRoutes = [NEIPv4Route.default()]
            return settings
        }()
        // Dns needed on mac
        settings.dnsSettings = {
            let settings = NEDNSSettings(servers: ["1.1.1.1", "8.8.8.8"])
//            settings.matchDomains = ["egg"]
            return settings
        }()
        setTunnelNetworkSettings(settings) { error in
            handler(error)
        }
    }

    override func startTunnel(options: [String : NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        guard let protocolConfiguration = protocolConfiguration as? NETunnelProviderProtocol,
              let providerConfiguration = protocolConfiguration.providerConfiguration,
              let config = providerConfiguration["clashConfig"] as? String
        else {
            completionHandler(TunnelError.noClashConfig)
            return
        }
        os_log(.default, "Clash set logger")
        MihomoKitSetRealTimeLogger(self)
        
        MihomoKitConvertsV2Ray("vless://9dad0de3-14c7-4f2a-9c52-922b2bdf1f9b@flow3eg.org:6013?security=reality&type=tcp&headerType=&flow=xtls-rprx-vision&path=&host=&sni=ea5ygoauth.com&fp=chrome&pbk=H-8QC83H44RgEJB8jMdif29G-kfPk99o8car2Lb0JRE&sid=37aa1f2f4f320b24#%F0%9F%9A%80%20EASYGO%20P-V%F0%9F%87%A9%F0%9F%87%AA933")
        
        os_log(.default, "Пытаюсь встать")
        var setupError: NSError? = nil
        MihomoKitSetup(self, nil, config, &setupError)
        if let error = setupError {
            os_log(.error, "Cannot start, ", error.localizedDescription)
            completionHandler(error)
            return
        }
        os_log(.default, "Successfully started")
        setSetings { error in
            if let error = error {
                completionHandler(error)
            } else {
                completionHandler(nil)
                DispatchQueue.main.async { self.readPackets() }
            }
        }
    }
    
    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        // Add code here to start the process of stopping the tunnel.
        completionHandler()
    }
    
    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        // Add code here to handle the message.
        if let handler = completionHandler {
            handler(messageData)
        }
    }
    
    override func sleep(completionHandler: @escaping () -> Void) {
        // Add code here to get ready to sleep.
        completionHandler()
    }
    
    override func wake() {
        // Add code here to wake up.
    }
}
