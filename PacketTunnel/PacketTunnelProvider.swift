import NetworkExtension
import os.log

// Import Libbox when the framework is available
// import Libbox

/// Packet Tunnel Provider — runs sing-box as a library inside Network Extension.
///
/// sing-box is compiled as Libbox.xcframework via gomobile and linked into this target.
/// The framework is built automatically in GitHub Actions CI.
class PacketTunnelProvider: NEPacketTunnelProvider {

    private let logger = Logger(subsystem: "com.croakvpn.CroakVPN.PacketTunnel", category: "tunnel")

    // Uncomment when Libbox is linked:
    // private var boxService: LibboxBoxService?

    // MARK: - Tunnel Lifecycle

    override func startTunnel(options: [String: NSObject]? = nil) async throws {
        logger.info("Starting CroakVPN tunnel...")

        // Read config from shared App Group container
        let appGroupID = "group.com.croakvpn.CroakVPN"
        guard let sharedDir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) else {
            logger.error("Cannot access App Group container")
            throw makeError("Нет доступа к App Group")
        }

        let configURL = sharedDir.appendingPathComponent("config.json")
        guard FileManager.default.fileExists(atPath: configURL.path) else {
            logger.error("Config not found at \(configURL.path)")
            throw makeError("Конфигурация не найдена")
        }

        let configPath = configURL.path
        logger.info("Config path: \(configPath)")

        // Configure tunnel network settings
        let networkSettings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "172.19.0.1")

        // IPv4
        let ipv4 = NEIPv4Settings(addresses: ["172.19.0.1"], subnetMasks: ["255.255.255.252"])
        ipv4.includedRoutes = [NEIPv4Route.default()]
        networkSettings.ipv4Settings = ipv4

        // IPv6
        let ipv6 = NEIPv6Settings(addresses: ["fdfe:dcba:9876::1"], networkPrefixLengths: [126])
        ipv6.includedRoutes = [NEIPv6Route.default()]
        networkSettings.ipv6Settings = ipv6

        // DNS
        networkSettings.dnsSettings = NEDNSSettings(servers: ["8.8.8.8", "1.1.1.1"])
        networkSettings.mtu = 1500

        try await setTunnelNetworkSettings(networkSettings)
        logger.info("Tunnel network settings applied")

        // ──────────────────────────────────────────────
        // Start sing-box via Libbox
        // ──────────────────────────────────────────────
        // Uncomment when Libbox.xcframework is linked:
        //
        // var error: NSError?
        // let service = LibboxNewService(configPath, &error)
        // if let error = error {
        //     logger.error("Libbox init failed: \(error.localizedDescription)")
        //     throw error
        // }
        // try service?.start()
        // self.boxService = service
        // logger.info("sing-box started via Libbox")
        // ──────────────────────────────────────────────

        logger.info("Tunnel started successfully")
    }

    override func stopTunnel(with reason: NEProviderStopReason) async {
        logger.info("Stopping tunnel, reason: \(String(describing: reason))")

        // Uncomment when Libbox is linked:
        // boxService?.close()
        // boxService = nil

        logger.info("Tunnel stopped")
    }

    override func handleAppMessage(_ messageData: Data) async -> Data? {
        // IPC: main app can request traffic stats here
        return nil
    }

    // MARK: - Helpers

    private func makeError(_ message: String) -> NSError {
        NSError(domain: "CroakVPN", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
