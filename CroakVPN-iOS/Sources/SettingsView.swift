import SwiftUI

struct SettingsView: View {
    @ObservedObject var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.11, green: 0.12, blue: 0.15)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {

                        // MARK: - Подписка
                        Text("Подписка")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.top, 8)

                        Button(action: {
                            Task {
                                await vm.refreshSubscription()
                                dismiss()
                            }
                        }) {
                            Text("Обновить подписку")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(red: 0.30, green: 0.78, blue: 0.35))
                                )
                                .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)

                        Button(action: { showDeleteConfirm = true }) {
                            Text("Удалить подписку")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.red, lineWidth: 1.5)
                                )
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .background(Color.gray.opacity(0.3))

                        // MARK: - О приложении
                        Text("О приложении")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)

                        HStack {
                            Text("Версия")
                                .font(.system(size: 15))
                                .foregroundColor(.white)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                        }

                        Button(action: {
                            if let url = URL(string: "https://t.me/croakvpnbot") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Text("Поддержка")
                                    .font(.system(size: 15))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("@croakvpnbot")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(red: 0.30, green: 0.78, blue: 0.35))
                                Image(systemName: "arrow.up.right.square")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                            }
                        }

                        if let error = vm.errorMessage {
                            Text(error)
                                .font(.system(size: 13))
                                .foregroundColor(.red)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                        .foregroundColor(Color(red: 0.30, green: 0.78, blue: 0.35))
                }
            }
        }
        .alert("Удалить подписку?", isPresented: $showDeleteConfirm) {
            Button("Удалить", role: .destructive) {
                vm.clearSubscription()
                dismiss()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("VPN будет отключён, конфигурация удалена.")
        }
    }
}
