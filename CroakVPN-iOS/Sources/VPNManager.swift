import Foundation
import NetworkExtension
import Combine

@MainActor
final class VPNManager: ObservableObject {

    static let shared = VPNManager()

    @Published var connectionState: ConnectionState = .disconnected
    @Published var trafficStats = TrafficStats()
    @Published var elapsedTime: TimeInterval = 0

    /// Must match PacketTunnel target bundle ID
    private let tunnelBundleID = "com.croakvpn.CroakVPN.PacketTunnel"

    private var vpnManager: NETunnelProviderManager?
    private var statusObserver: NSObjectProtocol?
    private var elapsedTimer: Timer?
    private var connectTime: Date?

    private init() {
        Task { await loadManager() }
    }

    // MARK: - Load/Create VPN Manager

    private func loadManager() async {
        do {
            let managers = try await NETunnelProviderManager.loadAllFromPreferences()
            if let existing = managers.first(where: {
                ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == tunnelBundleID
            }) {
                vpnManager = existing
            } else {
                vpnManager = createManager()
            }
            observeStatus()
            updateState()
        } catch {
            connectionState = .error("Не удалось загрузить VPN: \(error.localizedDescription)")
        }
    }

    private func createManager() -> NETunnelProviderManager {
        let manager = NETunnelProviderManager()
        manager.localizedDescription = "CroakVPN"

        let proto = NETunnelProviderProtocol()
        proto.providerBundleIdentifier = tunnelBundleID
        proto.serverAddress = "CroakVPN"
        proto.disconnectOnSleep = false
        manager.protocolConfiguration = proto
        manager.isEnabled = true

        return manager
    }

    // MARK: - Observe VPN Status

    private func observeStatus() {
        statusObserver.map { NotificationCenter.default.removeObserver($0) }
        guard let connection = vpnManager?.connection else { return }

        statusObserver = NotificationCenter.default.addObserver(
            forName: .NEVPNStatusDidChange,
            object: connection,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateState()
            }
        }
    }

    private func updateState() {
        guard let status = vpnManager?.connection.status else {
            connectionState = .disconnected
            return
        }

        switch status {
        case .connected:
            connectionState = .connected
            if connectTime == nil {
                connectTime = Date()
                startTimer()
            }
        case .connecting, .reasserting:
            connectionState = .connecting
        case .disconnecting:
            connectionState = .disconnecting
        case .disconnected:
            connectionState = .disconnected
            stopTimer()
            connectTime = nil
            elapsedTime = 0
            trafficStats = TrafficStats()
        case .invalid:
            connectionState = .error("Конфигурация недействительна")
        @unknown default:
            connectionState = .disconnected
        }
    }

    // MARK: - Connect

    func connect() async {
        guard connectionState == .disconnected || {
            if case .error = connectionState { return true }
            return false
        }() else { return }

        connectionState = .connecting

        guard PrefsManager.shared.getSingboxConfig() != nil else {
            connectionState = .error("Нет конфигурации. Добавьте подписку.")
            return
        }

        do {
            guard let manager = vpnManager else {
                connectionState = .error("VPN менеджер не инициализирован")
                return
            }

            manager.isEnabled = true
            try await manager.saveToPreferences()
            try await manager.loadFromPreferences()

            // Pass config path to extension
            let configPath = PrefsManager.shared.singboxConfigPath.path
            let options: [String: NSObject] = ["configPath": configPath as NSObject]

            try manager.connection.startVPNTunnel(options: options)

        } catch {
            if (error as NSError).code == 1 {
                connectionState = .error("Разрешите VPN в настройках")
            } else {
                connectionState = .error(error.localizedDescription)
            }
        }
    }

    // MARK: - Disconnect

    func disconnect() {
        guard connectionState == .connected || connectionState == .connecting else { return }
        vpnManager?.connection.stopVPNTunnel()
    }

    // MARK: - Timer

    private func startTimer() {
        elapsedTimer?.invalidate()
        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let start = self.connectTime else { return }
                self.elapsedTime = Date().timeIntervalSince(start)
            }
        }
    }

    private func stopTimer() {
        elapsedTimer?.invalidate()
        elapsedTimer = nil
    }

    // MARK: - Helpers

    var formattedElapsed: String {
        let total = Int(elapsedTime)
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }
}
