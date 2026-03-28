import SwiftUI

struct SubscriptionSetupView: View {
    @ObservedObject var vm: AppViewModel

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(onSettings: {})

            Spacer()

            VStack(spacing: 24) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 56))
                    .foregroundColor(Color(red: 0.30, green: 0.78, blue: 0.35))

                Text("Добавьте подписку")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)

                Text("Вставьте URL подписки из\n@croakvpnbot")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)

                TextField("https://...", text: $vm.subscriptionURL)
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(red: 0.14, green: 0.15, blue: 0.18))
                    )
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .keyboardType(.URL)
                    .padding(.horizontal, 28)

                if let error = vm.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding(.horizontal, 28)
                }

                Button(action: {
                    Task { await vm.addSubscription() }
                }) {
                    Group {
                        if vm.isLoading {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .scaleEffect(0.9)
                                .tint(.white)
                        } else {
                            Text("Подключить")
                                .font(.system(size: 16, weight: .semibold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(red: 0.30, green: 0.78, blue: 0.35))
                    )
                    .foregroundColor(.white)
                }
                .buttonStyle(.plain)
                .disabled(vm.isLoading)
                .padding(.horizontal, 28)

                Button(action: {
                    if let clipboardText = UIPasteboard.general.string {
                        vm.subscriptionURL = clipboardText
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 13))
                        Text("Вставить из буфера")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(Color(red: 0.30, green: 0.78, blue: 0.35))
                }
            }

            Spacer()

            FooterView()
                .padding(.bottom, 16)
        }
    }
}
