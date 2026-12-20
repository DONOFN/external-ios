import SwiftUI
import UIKit
import AVFoundation
import CryptoKit

// MARK: - Jogos (FF e FF MAX = containers/bundle IDs diferentes)

enum GameID: String, CaseIterable, Identifiable {
    case ff
    case ffmax

    var id: String { rawValue }

    var bundleID: String {
        switch self {
        case .ff: return "com.dts.freefireth"
        case .ffmax: return "com.dts.freefiremax"
        }
    }
    var title: String {
        switch self {
        case .ff: return "FREE FIRE"
        case .ffmax: return "FREE FIRE MAX"
        }
    }
    var subtitle: String {
        switch self {
        case .ff: return "NORMAL"
        case .ffmax: return "MAX"
        }
    }
    var launchScheme: String {
        switch self {
        case .ff: return "freefireth"
        case .ffmax: return "freefiremax"
        }
    }
    var systemImage: String {
        switch self {
        case .ff: return "flame.fill"
        case .ffmax: return "bolt.car.fill"
        }
    }
}

// MARK: - Root: banner + seletor de jogo + abas (Funções / Texturas / Config)

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: LicenseManager

    @StateObject private var patchStore = PatchProjectStore()
    @State private var selectedGame: GameID = .ff
    @State private var selectedTab = 0
    @State private var showCleaner = false
    @State private var patchOperationBusy = false
    @State private var patchMessage = "PRONTO PARA INJETAR"

    var body: some View {
        ZStack {
            AnimatedHyperBackdrop()

            VStack(spacing: 12) {
                header
                BannerView()
                gameSelector
                tabs
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showCleaner) {
            CleanerView()
        }
        .sheet(item: $patchStore.passwordRequest, onDismiss: patchStore.cancelUnlock) { _ in
            PatchUnlockPrompt(store: patchStore)
        }
    }

    // MARK: header

    private var header: some View {
        HStack(spacing: 10) {
            AppLogo(size: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text(AppBranding.appName)
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white)
                Text(AppBranding.tagline)
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(1.6)
                    .foregroundStyle(AppTheme.accent)
            }
            Spacer()
            StatusPill(text: patchOperationBusy ? "PROCESSANDO" : "PRONTO", color: patchOperationBusy ? .orange : .green)
        }
    }

    // MARK: seletor de jogo

    private var gameSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "SELECIONE O JOGO", icon: "gamecontroller.fill")
            HStack(spacing: 12) {
                ForEach(GameID.allCases) { game in
                    GameCard(
                        title: game.title,
                        subtitle: selectedGame == game ? "SELECIONADO" : game.subtitle,
                        systemImage: game.systemImage,
                        isSelected: selectedGame == game
                    ) {
                        guard selectedGame != game else { return }
                        selectedGame = game
                        patchMessage = "PRONTO PARA INJETAR"
                        log("game: selected \(game.title)")
                    }
                }
            }
        }
    }

    // MARK: abas

    private var tabs: some View {
        TabView(selection: $selectedTab) {
            funcoesTab
                .tabItem { Label("Funções", systemImage: "slider.horizontal.3") }
                .tag(0)
            texturasTab
                .tabItem { Label("Texturas", systemImage: "square.grid.3x3.fill") }
                .tag(1)
            configTab
                .tabItem { Label("Config", systemImage: "gearshape.fill") }
                .tag(2)
        }
        .tint(AppTheme.accent)
    }

    // MARK: aba Funções

    private var funcoesTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                patchesCard
                launchCard
                statusCard
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }

    private var patchesCard: some View {
        CleanCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(text: "FUNÇÕES — \(selectedGame.title)", icon: "bolt.fill")
                ForEach(Array(Self.functions.enumerated()), id: \.offset) { index, fn in
                    ToggleRow(
                        title: fn.name,
                        subtitle: fn.subtitle,
                        icon: index == 0 ? "scope.fill" : "bolt.fill",
                        isOn: isActive(fn, selectedGame),
                        isBusy: patchOperationBusy || fn.file == nil
                    ) {
                        toggleFile(fn)
                    }
                    if index != Self.functions.count - 1 {
                        Divider().overlay(Color.white.opacity(0.06))
                    }
                }
                HStack(spacing: 8) {
                    Circle()
                        .fill(patchMessage.localizedCaseInsensitiveContains("SUCESSO") ? .green : AppTheme.accent)
                        .frame(width: 7, height: 7)
                    Text(patchMessage)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                        .lineLimit(2)
                    Spacer()
                }
            }
        }
    }

    private var launchCard: some View {
        CleanCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(text: "ABRIR JOGO", icon: "arrow.up.forward.app.fill")
                HStack(spacing: 12) {
                    launchButton(game: .ff)
                    launchButton(game: .ffmax)
                }
                Button {
                    showCleaner = true
                } label: {
                    Label("Clean Cache & Temp", systemImage: "trash.slash.fill")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.cardStroke, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func launchButton(game: GameID) -> some View {
        Button {
            openGame(scheme: game.launchScheme)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                Image(systemName: "arrow.up.right.square.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
                Text(game.title)
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(game.subtitle)
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
            .padding(.horizontal, 14)
            .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(AppTheme.accent.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var statusCard: some View {
        CleanCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(text: "DISPOSITIVO", icon: "iphone")
                infoRow(icon: "apple.logo", title: "iOS", value: AppInfo.osVersion)
                infoRow(icon: "iphone", title: "Device", value: AppInfo.displayMachineName)
                infoRow(icon: "checkmark.seal.fill", title: "Support", value: appState.isSupported ? "SUPPORTED" : "UNSUPPORTED", color: appState.isSupported ? .green : .red)
            }
        }
    }

    private func infoRow(icon: String, title: String, value: String, color: Color = .white) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 22)
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(color)
        }
        .padding(.top, 6)
    }

    // MARK: aba Texturas

    private var texturasTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                CleanCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(text: "TEXTURAS — \(selectedGame.title)", icon: "square.grid.3x3.fill")
                        emptyHint(icon: "photo.on.rectangle.angled", text: "Texturas e arquivos novos chegam direto do site.\nSobe no admin e aparece aqui sem atualizar o app.")
                    }
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }

    // MARK: aba Config

    private var configTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                licenseCard
                aboutCard
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }

    private var licenseCard: some View {
        CleanCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(text: "LICENÇA", icon: "key.fill")
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Key ativa neste aparelho")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.6))
                        Text(maskedKey())
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    StatusPill(text: licenseManager.isActive ? "ATIVA" : "—", color: licenseManager.isActive ? .green : .orange)
                }
                Button {
                    licenseManager.deactivate()
                } label: {
                    Text("TROCAR KEY")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(AppTheme.accent.opacity(0.85), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func maskedKey() -> String {
        guard let key = licenseManager.rememberedKey(), !key.isEmpty else { return "—" }
        guard key.count > 6 else { return key }
        return "\(key.prefix(3))••••\(key.suffix(3))"
    }

    private var aboutCard: some View {
        CleanCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(text: "SOBRE", icon: "info.circle.fill")
                infoRow(icon: "app.badge.fill", title: "App", value: AppBranding.appName)
                infoRow(icon: "number", title: "Versão", value: appVersion)
                infoRow(icon: "cpu", title: "Exploit", value: appState.exploitStatus.isSuccess ? "OK" : "—", color: appState.exploitStatus.isSuccess ? .green : .white)
            }
        }
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    // MARK: helpers

    private func emptyHint(icon: String, text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: AppTheme.emptyIconSize, weight: .medium))
                .foregroundStyle(.white.opacity(0.35))
            Text(text)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }

    // MARK: catálogo de funções (nome EN em inglês — mais clean; i18n vem depois na Config)

    struct FunctionDef {
        let name: String
        let subtitle: String
        /// Nome do arquivo bundled (Patches/). nil = ainda não chegou (vem pelo site).
        let file: String?
        /// Subpasta dentro do container do jogo onde o arquivo é injetado
        /// (caminho exato que o reader mandou: a pasta do assetindexer original).
        var path: String = "Documents/contentcache/Compulsory/ios/gameassetbundles/avatar"
    }

    /// Ordem = a do reader. PRECISION primeiro (mais chamativo).
    /// As mesmas 6 funções valem pros DOIS jogos (FF e FF MAX); o set de
    /// arquivos do MAX chega pelo site depois. Nomes em PT-BR.
    static let functions: [FunctionDef] = [
        .init(name: "PRECISION", subtitle: "Mira precisa", file: nil),
        .init(name: "HS ALTO", subtitle: "HS alto na cabeça", file: nil),
        .init(name: "HS PESCOÇO", subtitle: "HS no pescoço", file: nil),
        .init(name: "HS PEITO", subtitle: "HS no peito", file: nil),
        .init(name: "BALA MAGICA", subtitle: "Balas mágicas", file: "assetindexer.dPZCmLmuumo4oaLW"),
        .init(name: "ANTENA", subtitle: "Antena na mão", file: nil),
    ]

    // MARK: injeção de arquivo direto (bundled → container do jogo, com backup)

    private func bundledFileURL(_ name: String) -> URL? {
        Bundle.main.urls(forResourcesWithExtension: nil, subdirectory: nil)?
            .first { $0.lastPathComponent == name }
    }

    private func containerRoot(_ game: GameID) -> URL? {
        guard let path = ContainerStore.resolveAppContainerPath(bundleID: game.bundleID) else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    private func destURL(_ fn: FunctionDef, _ game: GameID) -> URL? {
        containerRoot(game)?
            .appendingPathComponent(fn.path)
            .appendingPathComponent(fn.file ?? "")
    }

    private func backupURL(_ fn: FunctionDef, _ game: GameID) -> URL? {
        guard let base = try? PatchProjectLibrary.backupRootURL() else { return nil }
        return base
            .appendingPathComponent("DirectFiles")
            .appendingPathComponent(game.rawValue)
            .appendingPathComponent(fn.file ?? "")
    }

    private func sha(_ url: URL) -> Data? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return Data(SHA256.hash(data: data))
    }

    private func isActive(_ fn: FunctionDef, _ game: GameID) -> Bool {
        guard let file = fn.file,
              let src = bundledFileURL(file),
              let dest = destURL(fn, game) else { return false }
        return sha(src) == sha(dest)
    }

    private func toggleFile(_ fn: FunctionDef) {
        guard !patchOperationBusy else { return }
        guard let file = fn.file, let src = bundledFileURL(file) else {
            patchMessage = "ARQUIVO AINDA NÃO ENVIADO PELO SITE"
            return
        }
        let game = selectedGame
        guard let dest = destURL(fn, game), let bak = backupURL(fn, game) else {
            patchMessage = "JOGO NÃO ACHADO — INSTALE O \(game.title)"
            return
        }
        patchOperationBusy = true
        patchMessage = "PROCESSANDO — \(fn.name)"

        DispatchQueue.global(qos: .userInitiated).async {
            enum Res {
                case on
                case off
                case fail(String)
            }
            let fm = FileManager.default
            let result: Res
            do {
                if self.isActive(fn, game) {
                    if fm.fileExists(atPath: bak.path) {
                        if fm.fileExists(atPath: dest.path) { try fm.removeItem(at: dest) }
                        try fm.copyItem(at: bak, to: dest)
                        try fm.removeItem(at: bak)
                    } else if fm.fileExists(atPath: dest.path) {
                        try fm.removeItem(at: dest)
                    }
                    result = .off
                } else {
                    if fm.fileExists(atPath: dest.path), !fm.fileExists(atPath: bak.path) {
                        try fm.createDirectory(at: bak.deletingLastPathComponent(), withIntermediateDirectories: true)
                        try fm.copyItem(at: dest, to: bak)
                    }
                    try fm.createDirectory(at: dest.deletingLastPathComponent(), withIntermediateDirectories: true)
                    if fm.fileExists(atPath: dest.path) { try fm.removeItem(at: dest) }
                    try fm.copyItem(at: src, to: dest)
                    result = .on
                }
            } catch {
                result = .fail(error.localizedDescription)
            }

            DispatchQueue.main.async {
                switch result {
                case .on:
                    self.patchMessage = "SUCESSO — \(fn.name) injetado"
                    PatchAudioFeedback.bypassActivated()
                case .off:
                    self.patchMessage = "SUCESSO — \(fn.name) restaurado"
                    PatchAudioFeedback.originalRestored()
                case .fail(let message):
                    self.patchMessage = "FALHOU — \(message)"
                }
                self.patchOperationBusy = false
            }
        }
    }

    private func openGame(scheme: String) {
        guard let url = URL(string: "\(scheme)://") else { return }
        UIApplication.shared.open(url, options: [:]) { success in
            log("launch: \(scheme) success=\(success)")
        }
    }
}

// MARK: - unlock de pacote com senha

private struct PatchUnlockPrompt: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PatchProjectStore
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Senha do pacote", text: $password)
                        .textContentType(.password)
                        .submitLabel(.done)
                        .onSubmit(unlock)
                        .onChange(of: password) { _ in store.clearUnlockError() }
                    if let errorKey = store.unlockErrorKey {
                        Text(AppLanguage.english.text(errorKey))
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("Digite a senha uma vez para desbloquear este pacote neste aparelho.")
                }
            }
            .navigationTitle("Desbloquear pacote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Desbloquear", action: unlock)
                        .disabled(password.isEmpty || store.isBusy)
                }
            }
        }
    }

    private func unlock() {
        guard !password.isEmpty else { return }
        store.unlock(password: password)
    }
}

// MARK: - feedback de voz

private enum PatchAudioFeedback {
    private static let synthesizer = AVSpeechSynthesizer()
    static func bypassActivated() { speak("Bypass ativado") }
    static func originalRestored() { speak("Bypass desativado") }
    private static func speak(_ message: String) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true, options: [])
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: message)
        let voices = AVSpeechSynthesisVoice.speechVoices()
        utterance.voice = voices.first(where: {
            ($0.language.hasPrefix("pt-BR") || $0.language.hasPrefix("pt-PT") || $0.language.hasPrefix("pt")) && $0.gender == .female && $0.quality == .enhanced
        }) ?? voices.first(where: {
            $0.language.hasPrefix("pt-BR") || $0.language.hasPrefix("pt-PT") || $0.language.hasPrefix("pt")
        }) ?? AVSpeechSynthesisVoice(language: "pt-BR")
        utterance.rate = 0.43
        utterance.pitchMultiplier = 1.10
        utterance.volume = 0.90
        synthesizer.speak(utterance)
    }
}