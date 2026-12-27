import SwiftUI

/// Small editorial design system shared by Atlas iPhone screens.
/// Native system backgrounds remain adaptive for Light/Dark Mode.
enum AtlasEditorialStyle {
    static let canvas = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.08, blue: 0.08, alpha: 1)
            : UIColor(red: 0.98, green: 0.96, blue: 0.92, alpha: 1)
    })
    static let surface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.16, green: 0.13, blue: 0.13, alpha: 1)
            : UIColor(red: 1.00, green: 0.99, blue: 0.97, alpha: 1)
    })
    static let brand = Color(red: 0.33, green: 0.035, blue: 0.12)
    static let gold = Color(red: 0.82, green: 0.67, blue: 0.40)
    static let ink = Color.primary
    static let accent = Color(uiColor: UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return UIColor(red: 0.91, green: 0.76, blue: 0.55, alpha: 1)
        }
        return UIColor(red: 0.42, green: 0.08, blue: 0.20, alpha: 1)
    })
    static let mutedBorder = Color.primary.opacity(0.07)
}

struct AtlasBrandMark: View {
    var body: some View {
        Image("AtlasLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 138, height: 34)
            .accessibilityLabel("Opera+ Atlas")
    }
}

struct AtlasBrandNavigationModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .principal) { AtlasBrandMark() }
            }
            .toolbarBackground(AtlasEditorialStyle.brand, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

extension View {
    func atlasBrandNavigation() -> some View {
        modifier(AtlasBrandNavigationModifier())
    }
}

struct AtlasIntroCard: View {
    let count: Int
    let city: String

    var body: some View {
        ZStack(alignment: .trailing) {
            LinearGradient(
                colors: [AtlasEditorialStyle.brand, Color(red: 0.20, green: 0.025, blue: 0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .strokeBorder(AtlasEditorialStyle.gold.opacity(0.32), lineWidth: 1)
                .frame(width: 190, height: 190)
                .overlay {
                    Image(systemName: "theatermasks")
                        .font(.system(size: 76, weight: .ultraLight))
                        .foregroundStyle(AtlasEditorialStyle.gold.opacity(0.60))
                }
                .offset(x: 54, y: -2)

            VStack(alignment: .leading, spacing: 9) {
                Text("In scena")
                    .font(.system(.largeTitle, design: .serif).weight(.medium))
                    .foregroundStyle(.white)
                Text("Le prossime rappresentazioni d’opera in Italia.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                HStack(spacing: 7) {
                    Image(systemName: "calendar")
                    Text("\(count) \(count == 1 ? "produzione" : "produzioni")")
                    Text("·")
                    Text(city).lineLimit(1)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AtlasEditorialStyle.gold)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 178, alignment: .leading)
        }
        .frame(height: 178)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
struct AtlasEventCategoryLabel: View {
    let category: String

    private var title: String {
        switch category {
        case "program": "PROGRAMMA"
        case "group": "TOURNÉE"
        default: "PRODUZIONE"
        }
    }

    var body: some View {
        Text(title)
            .font(.system(.caption2, design: .rounded).weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AtlasEditorialStyle.accent)
            .accessibilityLabel(title.localizedCapitalized)
    }
}

struct AtlasEventCard: View {
    let event: AtlasGuideEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 14) {
                GuideArtworkView(artwork: event.artwork, height: 100)
                VStack(alignment: .leading, spacing: 5) {
                    AtlasEventCategoryLabel(category: event.category)
                    Text(event.title)
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let composer = event.composer, !composer.isEmpty {
                        Text(composer)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Text(event.location)
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                        Text(AtlasDates.label(event.nextDate))
                        if event.dates.count > 1 {
                            Text("·")
                            Text("\(event.dates.count) date")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            AtlasArtworkCreditCaption(artwork: event.artwork)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AtlasEditorialStyle.surface,
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(AtlasEditorialStyle.mutedBorder)
        }
        .accessibilityElement(children: .combine)
    }
}

enum AtlasOfficialDestination {
    /// An actual booking CTA is shown only if a distinct ticket URL
    /// was published explicitly for this performance.
    static func httpsURL(_ text: String?) -> URL? {
        guard let text, let url = URL(string: text),
              url.scheme?.lowercased() == "https",
              let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil else {
            return nil
        }
        return url
    }

    static func ticketURL(for date: AtlasGuideDate) -> URL? {
        httpsURL(date.ticketURL)
    }

    static func programmeURL(for date: AtlasGuideDate) -> URL? {
        httpsURL(date.sourceURL)
    }
}

struct AtlasPerformanceCard: View {
    let date: AtlasGuideDate

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AtlasDates.label(date.localDate))
                .font(.system(.headline, design: .serif).weight(.semibold))
            HStack(spacing: 7) {
                Label(date.timeLabel, systemImage: "clock")
                Text("·")
                Text(date.city)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            Text(date.venueName)
                .font(.subheadline)

            if let ticket = AtlasOfficialDestination.ticketURL(for: date) {
                Link(destination: ticket) {
                    Label("Biglietteria ufficiale", systemImage: "ticket")
                }
                .font(.subheadline.weight(.semibold))
            }
            if let page = AtlasOfficialDestination.programmeURL(for: date),
               page != AtlasOfficialDestination.ticketURL(for: date) {
                Link(destination: page) {
                    Label("Programma sul sito ufficiale", systemImage: "arrow.up.right.square")
                }
                .font(.subheadline)
            }
        }
        .padding(.vertical, 5)
    }
}
