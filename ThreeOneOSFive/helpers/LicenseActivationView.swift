import SwiftUI

// MARK: - Tela de ativação (key EXTERNAL IOS) — clean

struct LicenseActivationView: View {
    @ObservedObject var manager: LicenseManager
    @State private var key = ""
    @FocusState private var keyFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedHyperBackdrop()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 56)

                        Text(AppBranding.appName)
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .tracking(3)
                            .foregroundStyle(.white)

                        Text("Version \(appVersion)")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .padding(.top, 5)

                        VStack(spacing: 16) {
                            HStack(spacing: 10) {
                                Image(systemName: manager.isBusy ? "arrow.triangle.2.circlepath" : "key.fill")
                                    .foregroundStyle(AppTheme.accent)
                                    .font(.system(size: 16, weight: .bold))
                                Text(manager.isBusy ? "Verificando key" : "Key necessária")
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                Spacer()
                            }

                            Text("Insira sua key \(AppBranding.appName) para continuar")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.68))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            TextField("Sua key", text: $key)
                                .focused($keyFocused)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .onSubmit { activate() }
                                .font(.system(size: 16, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .frame(height: 54)
                                .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(AppTheme.accent.opacity(0.45), lineWidth: 1))

                            Toggle("Lembrar key neste aparelho", isOn: $manager.rememberKey)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.72))
                                .tint(AppTheme.accent)

                            Button(action: activate) {
                                HStack(spacing: 9) {
                                    Image(systemName: manager.isBusy ? "hourglass" : "checkmark.shield.fill")
                                    Text(manager.isBusy ? "VERIFICANDO…" : "ATIVAR E CONTINUAR")
                                }
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, minHeight: 54)
                                .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                                .shadow(color: AppTheme.accent.opacity(0.30), radius: 14, y: 7)
                            }
                            .buttonStyle(.plain)
                            .disabled(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || manager.isBusy)
                            .opacity(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.48 : 1)

                            if let message = manager.message {
                                Text(message)
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(.red.opacity(0.95))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }

                            if let contactOwner = manager.contactOwner,
                               let contactURL = ownerURL(from: contactOwner) {
                                Button("Contactar suporte…") {
                                    UIApplication.shared.open(contactURL)
                                }
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.secondaryAccent)
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(20)
                        .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous).stroke(AppTheme.cardStroke, lineWidth: 1))
                        .padding(.horizontal, 22)
                        .padding(.top, 30)

                        Spacer(minLength: 56)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private func activate() {
        keyFocused = false
        manager.activate(key: key)
    }

    private func ownerURL(from value: String) -> URL? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") {
            return URL(string: trimmed)
        }
        if trimmed.hasPrefix("@") {
            return URL(string: "https://t.me/" + String(trimmed.dropFirst()))
        }
        return URL(string: "https://t.me/" + trimmed)
    }
}