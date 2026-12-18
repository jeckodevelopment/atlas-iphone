import SwiftUI

/// Small editorial design system shared by Atlas iPhone screens.
/// Native system backgrounds remain adaptive for Light/Dark Mode.
enum AtlasEditorialStyle {
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let ink = Color.primary
    static let accent = Color(uiColor: UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return UIColor(red: 0.91, green: 0.76, blue: 0.55, alpha: 1)
        }
        return UIColor(red: 0.42, green: 0.27, blue: 0.13, alpha: 1)
    })
    static let mutedBorder = Color.primary.opacity(0.07)
}

struct AtlasIntroCard: View {
    let count: Int
    let city: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                Image(systemName: "theatermasks")
                    .accessibilityHidden(true)
                Text("OPERA+ ATLAS")
                    .tracking(1.6)
            }
            .font(.system(.caption2, design: .rounded).weight(.bold))
            .foregroundStyle(AtlasEditorialStyle.accent)

            Text("Scopri l’opera in scena")
                .font(.system(.title2, design: .serif).weight(.semibold))
                .foregroundStyle(AtlasEditorialStyle.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("Produzioni, date e teatri in una guida sempre a portata di mano.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 5) {
                Image(systemName: "calendar")
                Text("\(count) \(count == 1 ? "produzione" : "produzioni")")
                Text("·")
                Text(city)
                    .lineLimit(1)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AtlasEditorialStyle.surface,
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(AtlasEditorialStyle.mutedBorder)
        }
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
