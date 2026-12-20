import SwiftUI

// MARK: - EXTERNAL IOS · clean dark theme

enum AppTheme {
    // Preto/branco + accent vermelho — paleta clean dos prints.
    static let accent = Color(red: 0.82, green: 0.11, blue: 0.15)
    static let secondaryAccent = Color.white
    static let pageBackground = Color.black
    static let cardBackground = Color(red: 0.106, green: 0.106, blue: 0.114)
    static let cardStroke = Color.white.opacity(0.08)
    static let consoleBackground = Color(red: 0.035, green: 0.008, blue: 0.010)
    static let referenceCard = Color(red: 0.16, green: 0.012, blue: 0.018).opacity(0.78)
    static let pageInset: CGFloat = 16
    static let rowIconSize: CGFloat = 17
    static let rowIconFrame: CGFloat = 28
    static let fileRowIconSize: CGFloat = 17
    static let fileRowIconFrame: CGFloat = 30
    static let fileRowHeight: CGFloat = 60
    static let appIconSize: CGFloat = 32
    static let emptyIconSize: CGFloat = 30
    static let selectionIconSize: CGFloat = 18
    static let cornerCard: CGFloat = 22
    static let cornerBanner: CGFloat = 26
}

enum AppBranding {
    static let appName = "EXTERNAL IOS"
    static let tagline = "PATCH CONTROL CENTER"
    // TODO: trocar pelo nosso telegram quando tiver o handle.
    static let telegram = "https://t.me/ogios1"
    // Banner customizável: o reader joga banner.png (.png/.gif) em server\files\ e aparece aqui.
    static let bannerURL = URL(string: "https://externalios.duckdns.org/files/banner.png")
}

// MARK: - Fundo

struct AnimatedHyperBackdrop: View {
    @State private var animate = false
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AppTheme.pageBackground
                Circle()
                    .fill(AppTheme.accent.opacity(0.10))
                    .frame(width: 320, height: 320)
                    .blur(radius: 90)
                    .offset(x: animate ? 90 : -90, y: -proxy.size.height * 0.28)
                Circle()
                    .fill(Color.white.opacity(0.045))
                    .frame(width: 300, height: 300)
                    .blur(radius: 100)
                    .offset(x: animate ? -80 : 80, y: proxy.size.height * 0.3)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) { animate = true }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Componentes clean

struct CleanCard<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous).stroke(AppTheme.cardStroke, lineWidth: 1))
    }
}

struct SectionTitle: View {
    let text: String
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 8) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
            }
            Text(text)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(.white.opacity(0.55))
        }
    }
}

struct ToggleRow: View {
    let title: String
    var subtitle: String? = nil
    var icon: String = "bolt.fill"
    let isOn: Bool
    var isBusy = false
    var accentColor: Color = AppTheme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                AppRowIcon(systemName: icon, tint: isOn ? accentColor : .white.opacity(0.55))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                }
                Spacer()
                Toggle("", isOn: .constant(isOn))
                    .labelsHidden()
                    .tint(accentColor)
                    .allowsHitTesting(false)
            }
            .opacity(isBusy ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }
}

struct GameCard: View {
    // Tema: black → borda branca quando selecionado; white → borda preta (e vice versa).
    // O picker de tema entra na aba Config depois.
    @AppStorage("externalios.themeMode") private var themeMode = "black"

    let title: String
    var subtitle: String
    var systemImage: String
    var isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(isSelected ? AppTheme.accent : .white.opacity(0.6))
                Text(title)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(isSelected ? AppTheme.accent.opacity(0.9) : .white.opacity(0.4))
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
            .padding(14)
            .background(isSelected ? AppTheme.accent.opacity(0.10) : AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerCard, style: .continuous).stroke(isSelected ? (themeMode == "white" ? Color.black : Color.white) : AppTheme.cardStroke, lineWidth: isSelected ? 1.6 : 1))
        }
        .buttonStyle(.plain)
    }
}

struct BannerView: View {
    var body: some View {
        Group {
            if let url = AppBranding.bannerURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .frame(height: 160)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerBanner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerBanner, style: .continuous).stroke(AppTheme.cardStroke, lineWidth: 1))
    }

    private var fallback: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.accent.opacity(0.35), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 6) {
                Text("EXTERNAL IOS")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.white)
                Text("BANNER PERSONALIZÁVEL PELO SITE")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }
}

struct StatusPill: View {
    let text: String
    var color: Color = .green
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .shadow(color: color, radius: 5)
            Text(text)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.45), in: Capsule())
        .overlay(Capsule().stroke(AppTheme.cardStroke, lineWidth: 1))
    }
}

// MARK: - Componentes legados (mantidos p/ outras views compilarem)

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = AppTheme.accent
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(tint.opacity(0.12))
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .medium))
                .foregroundStyle(tint)
        }
        .frame(width: frameSize, height: frameSize)
        .accessibilityHidden(true)
    }
}

struct AppSearchField: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            TextField(prompt, text: $text)
                .font(.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 11)
        .frame(minHeight: 36)
        .background(
            Color(uiColor: .secondarySystemFill),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

struct AppLogo: View {
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let icon = UIImage(named: "AppIcon60x60")
                ?? Bundle.main.path(forResource: "AppIcon60x60@2x", ofType: "png").flatMap(UIImage.init(contentsOfFile:))
                ?? UIImage(named: "AppIcon") {
                Image(uiImage: icon)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.accent)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .accessibilityHidden(true)
    }
}