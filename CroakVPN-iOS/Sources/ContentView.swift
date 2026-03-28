import SwiftUI

struct ContentView: View {
    @StateObject private var vm = AppViewModel()

    var body: some View {
        ZStack {
            Color(red: 0.09, green: 0.10, blue: 0.13)
                .ignoresSafeArea()

            if vm.hasSubscription {
                MainView(vm: vm)
            } else {
                SubscriptionSetupView(vm: vm)
            }
        }
        .sheet(isPresented: $vm.showSettings) {
            SettingsView(vm: vm)
        }
    }
}

// MARK: - Main Connected View

struct MainView: View {
    @ObservedObject var vm: AppViewModel

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                gradient: Gradient(colors: [
                    tintColor.opacity(0.18),
                    tintColor.opacity(0.06),
                    Color.clear
                ]),
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                HeaderView(onSettings: { vm.showSettings = true })

                Spacer()

                ConnectButton(state: vm.connectionState) {
                    Task { await vm.toggleConnection() }
                }

                Text(vm.connectionState.displayText)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(statusColor)
                    .padding(.top, 20)

                if case .error(let msg) = vm.connectionState {
                    Text(msg)
                        .font(.system(size: 12))
                        .foregroundColor(.red.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 6)
                }

                Spacer()

                TrafficStatsView(stats: vm.trafficStats)
                    .padding(.bottom, 12)

                Text("Время: \(vm.formattedElapsed)")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.gray)
                    .padding(.bottom, 20)

                FooterView()
                    .padding(.bottom, 16)
            }
        }
    }

    private var statusColor: Color {
        switch vm.connectionState {
        case .connected:    return Color(red: 0.30, green: 0.78, blue: 0.35)
        case .connecting, .disconnecting: return .yellow
        case .error:        return .red
        default:            return .gray
        }
    }

    private var tintColor: Color {
        switch vm.connectionState {
        case .connected:    return Color(red: 0.30, green: 0.78, blue: 0.35)
        case .connecting:   return Color(red: 0.85, green: 0.65, blue: 0.15)
        case .error:        return Color(red: 0.85, green: 0.25, blue: 0.25)
        default:            return Color(red: 0.35, green: 0.38, blue: 0.42)
        }
    }
}

// MARK: - Header

struct HeaderView: View {
    var onSettings: () -> Void

    var body: some View {
        HStack {
            Text("CroakVPN")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Button(action: onSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
}

// MARK: - Connect Button

struct ConnectButton: View {
    let state: ConnectionState
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(ringColor.opacity(0.3), lineWidth: 5)
                    .frame(width: 160, height: 160)
                Circle()
                    .fill(fillColor)
                    .frame(width: 136, height: 136)
                    .shadow(color: fillColor.opacity(0.4), radius: 16, x: 0, y: 6)
                iconView
            }
        }
        .buttonStyle(.plain)
        .disabled(state == .connecting || state == .disconnecting)
    }

    @ViewBuilder
    private var iconView: some View {
        switch state {
        case .connected:
            Image(systemName: "checkmark")
                .font(.system(size: 48, weight: .semibold))
                .foregroundColor(.white)
        case .connecting, .disconnecting:
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(1.8)
                .tint(.white)
        case .error:
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 42, weight: .semibold))
                .foregroundColor(.white)
        default:
            Image(systemName: "power")
                .font(.system(size: 48, weight: .semibold))
                .foregroundColor(.white)
        }
    }

    private var fillColor: Color {
        switch state {
        case .connected:    return Color(red: 0.30, green: 0.78, blue: 0.35)
        case .connecting:   return Color(red: 0.85, green: 0.65, blue: 0.15)
        case .error:        return Color(red: 0.85, green: 0.25, blue: 0.25)
        default:            return Color(red: 0.35, green: 0.38, blue: 0.42)
        }
    }

    private var ringColor: Color {
        switch state {
        case .connected:    return Color(red: 0.30, green: 0.78, blue: 0.35)
        case .connecting:   return .yellow
        case .error:        return .red
        default:            return .gray
        }
    }
}

// MARK: - Traffic Stats

struct TrafficStatsView: View {
    let stats: TrafficStats

    var body: some View {
        HStack(spacing: 48) {
            VStack(spacing: 6) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                Text(stats.downloadSpeed)
                    .font(.system(size: 15, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                Text("Загрузка")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            VStack(spacing: 6) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                Text(stats.uploadSpeed)
                    .font(.system(size: 15, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                Text("Отдача")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Footer

struct FooterView: View {
    var body: some View {
        Button(action: {
            if let url = URL(string: "https://t.me/croakvpnbot") {
                UIApplication.shared.open(url)
            }
        }) {
            Text("@croakvpnbot")
                .font(.system(size: 12))
                .foregroundColor(.gray.opacity(0.5))
        }
    }
}
