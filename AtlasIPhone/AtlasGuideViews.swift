import SwiftUI

struct GuideRootView: View {
    @EnvironmentObject private var catalogStore: AtlasStore
    @StateObject private var guideStore = AtlasGuideStore()

    var body: some View {
        TabView {
            GuideInScenaView()
                .tabItem { Label("In scena", systemImage: "theatermasks") }
            GuideExploreView()
                .tabItem { Label("Esplora", systemImage: "magnifyingglass") }
            GuideFavoritesView()
                .tabItem { Label("Preferiti", systemImage: "bookmark") }
        }
        .tint(AtlasEditorialStyle.accent)
        .environmentObject(guideStore)
        .task(id: catalogStore.catalog?.reviewedOn) {
            if let catalog = catalogStore.catalog {
                await guideStore.refresh(catalog: catalog)
            }
        }
    }
}
struct GuideArtworkView: View {
    let artwork: AtlasArtwork?
    var height: CGFloat = 88

    var body: some View {
        Group {
            if let artwork, let url = URL(string: artwork.url) {
                AsyncImage(url: url, transaction: Transaction(animation: .easeInOut)) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit()
                    case .failure:
                        fallback
                    case .empty:
                        ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                    @unknown default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .frame(width: height * 0.82, height: height)
        .background(AtlasEditorialStyle.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityLabel(artwork?.alt ?? "Immagine non disponibile")
    }

    private var fallback: some View {
        Image(systemName: "theatermasks")
            .font(.title2)
            .foregroundStyle(AtlasEditorialStyle.accent)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct GuideEventRow: View {
    let event: AtlasGuideEvent

    var body: some View {
        AtlasEventCard(event: event)
    }
}

struct GuideInScenaView: View {
    @EnvironmentObject private var store: AtlasStore
    @EnvironmentObject private var guideStore: AtlasGuideStore
    @AppStorage("atlas.preferredCity") private var city = "Tutta Italia"
    @State private var days = 30
    @State private var query = ""

    var body: some View {
        NavigationStack {
            Group {
                if let guide = guideStore.guide {
                    List {
                        let events = guide.upcoming(in: days, city: city, matching: query)
                        AtlasIntroCard(count: events.count, city: city)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 14, leading: 16, bottom: 8, trailing: 16))
                        if store.offline || guideStore.offlineMessage != nil {
                            Section {
                                Label(guideStore.offlineMessage ?? "Catalogo offline: verifica date e disponibilità prima di partire.",
                                      systemImage: "wifi.slash")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        Section {
                            Picker("Città", selection: $city) {
                                Text("Tutta Italia").tag("Tutta Italia")
                                ForEach(cities(in: guide), id: \.self) { name in Text(name).tag(name) }
                            }
                            Picker("Periodo", selection: $days) {
                                Text("30 giorni").tag(30)
                                Text("90 giorni").tag(90)
                                Text("365 giorni").tag(365)
                            }
                        }
                        Section("Prossime rappresentazioni") {
                            if events.isEmpty {
                                ContentUnavailableView("Nessuna recita trovata", systemImage: "calendar.badge.exclamationmark",
                                    description: Text("Prova a cambiare città o periodo."))
                            } else {
                                ForEach(events) { event in
                                    NavigationLink {
                                        GuideEventDetailView(event: event)
                                    } label: {
                                        GuideEventRow(event: event)
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await store.refresh()
                        if let catalog = store.catalog {
                            await guideStore.refresh(catalog: catalog)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(AtlasEditorialStyle.canvas)
                } else if guideStore.isLoading || store.loading {
                    ProgressView("Caricamento Atlas…")
                } else {
                    ContentUnavailableView("Catalogo non disponibile", systemImage: "wifi.exclamationmark",
                        description: Text(guideStore.offlineMessage ?? store.message ?? "Controlla la connessione."))
                }
            }
            .navigationTitle("In scena")
            .atlasBrandNavigation()
            .searchable(text: $query, prompt: "Opera, compositore o teatro")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { GuideSettingsView() } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Impostazioni")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { GuideCalendarView() } label: {
                        Image(systemName: "calendar")
                    }
                    .accessibilityLabel("Apri calendario")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await store.refresh()
                            if let catalog = store.catalog {
                                await guideStore.refresh(catalog: catalog)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(store.loading || guideStore.isLoading)
                    .accessibilityLabel("Aggiorna catalogo")
                }
            }
        }
    }

    private func cities(in guide: AtlasGuide) -> [String] {
        Array(Set(guide.events.flatMap { $0.dates.map(\.city) })).sorted()
    }
}

struct GuideCalendarEntry: Identifiable {
    let event: AtlasGuideEvent
    let date: AtlasGuideDate
    var id: String { event.id + ":" + date.id }
}

struct GuideCalendarView: View {
    @EnvironmentObject private var guideStore: AtlasGuideStore

    private var entries: [GuideCalendarEntry] {
        (guideStore.guide?.events ?? [])
            .flatMap { event in event.dates.map { GuideCalendarEntry(event: event, date: $0) } }
            .filter { $0.date.localDate >= AtlasDates.today }
            .sorted { ($0.date.localDate, $0.date.startsAt ?? "") < ($1.date.localDate, $1.date.startsAt ?? "") }
    }

    var body: some View {
        Group {
            if guideStore.guide != nil {
                List {
                    if entries.isEmpty {
                        ContentUnavailableView("Nessuna recita in calendario",
                            systemImage: "calendar.badge.exclamationmark",
                            description: Text("Le prossime date appariranno quando saranno pubblicate da Atlas."))
                    } else {
                        ForEach(entries) { entry in
                            NavigationLink {
                                GuideEventDetailView(event: entry.event)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(AtlasDates.label(entry.date.localDate))
                                        .font(.system(.headline, design: .serif).weight(.semibold))
                                    Text(entry.event.title)
                                        .font(.system(.body, design: .serif).weight(.semibold))
                                    Text(entry.date.venueName + " · " + entry.date.city)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text(entry.date.timeLabel)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 5)
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(AtlasEditorialStyle.canvas)
            } else {
                ProgressView("Caricamento calendario…")
            }
        }
        .navigationTitle("Calendario")
        .navigationBarTitleDisplayMode(.inline)
        .atlasBrandNavigation()
    }
}

struct GuideEventDetailView: View {
    @EnvironmentObject private var store: AtlasStore
    @EnvironmentObject private var guideStore: AtlasGuideStore
    let event: AtlasGuideEvent

    var body: some View {
        List {
            Section {
                HStack(alignment: .top, spacing: 14) {
                    GuideArtworkView(artwork: event.artwork, height: 160)
                    VStack(alignment: .leading, spacing: 10) {
                        Text(event.title).font(.system(.title2, design: .serif).weight(.semibold))
                        if let composer = event.composer, !composer.isEmpty {
                            Text(composer).foregroundStyle(.secondary)
                        }
                        Text(event.location).font(.subheadline)
                    }
                }
            }
            if let guide = guideStore.guide {
                ForEach(event.workIDs, id: \.self) { workID in
                    if let editorial = guide.workEditorialByID[workID] {
                        AtlasWorkEditorialSection(editorial: editorial)
                    }
                }
            }
            Section("Rappresentazioni") {
                ForEach(event.dates) { date in
                    AtlasPerformanceCard(date: date)
                }
            }
            if let link = verifiedURL(event.detailURL) {
                Section {
                    Link("Scheda completa su Opera+ Atlas", destination: link)
                }
            }
            if event.artwork != nil {
                Section { ArtworkCreditsView(artwork: event.artwork) }
                    .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("In scena")
        .navigationBarTitleDisplayMode(.inline)
        .atlasBrandNavigation()
        .scrollContentBackground(.hidden)
        .background(AtlasEditorialStyle.canvas)
        .toolbar {
            Button {
                store.toggleFavorite("event", id: event.id)
            } label: {
                Image(systemName: store.isFavorite("event", id: event.id) ? "bookmark.fill" : "bookmark")
            }
            .accessibilityLabel(store.isFavorite("event", id: event.id) ? "Rimuovi dai preferiti" : "Salva tra i preferiti")
        }
    }
}

struct ArtworkCreditsView: View {
    let artwork: AtlasArtwork?

    var body: some View {
        if let artwork {
            VStack(alignment: .leading, spacing: 3) {
                if let credit = artwork.credit, !credit.isEmpty {
                    Text("Immagine: " + credit).font(.caption2).foregroundStyle(.secondary)
                }
                if let license = artwork.license, !license.isEmpty {
                    Text("Licenza: " + license).font(.caption2).foregroundStyle(.secondary)
                }
                if let link = verifiedURL(artwork.sourceURL) {
                    Link("Fonte dell'immagine", destination: link).font(.caption2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct AtlasWorkEditorialSection: View {
    let editorial: AtlasWorkEditorial

    private var premiere: String? {
        guard let history = editorial.history else { return nil }
        var details: [String] = []
        if let year = history.premiere_year { details.append(String(year)) }
        if let venue = history.premiere_venue, !venue.isEmpty { details.append(venue) }
        if let city = history.premiere_city, !city.isEmpty { details.append(city) }
        return details.isEmpty ? nil : details.joined(separator: " · ")
    }

    var body: some View {
        Section(editorial.title) {
            if let synopsis = editorial.synopsis, !synopsis.isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Sinossi").font(.subheadline.weight(.semibold))
                    Text(synopsis).font(.body)
                }
            }
            if let premiere {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Prima rappresentazione").font(.subheadline.weight(.semibold))
                    Text(premiere)
                    if let librettist = editorial.history?.librettist, !librettist.isEmpty {
                        Text("Libretto: " + librettist).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(Array((editorial.history?.sources ?? []).enumerated()), id: \.offset) { _, value in
                if let source = verifiedURL(value) {
                    Link("Fonte storica", destination: source).font(.caption)
                }
            }
        }
    }
}

struct GuideCategoryPicker: View {
    @Binding var selected: String
    let categories: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { selected = category }
                    } label: {
                        Text(category)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .foregroundStyle(selected == category ? Color.white : AtlasEditorialStyle.accent)
                            .background(selected == category ? AtlasEditorialStyle.brand : AtlasEditorialStyle.surface,
                                        in: Capsule())
                            .overlay { Capsule().strokeBorder(AtlasEditorialStyle.mutedBorder) }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 3)
        }
        .accessibilityElement(children: .contain)
    }
}

struct GuideExploreView: View {
    @EnvironmentObject private var guideStore: AtlasGuideStore
    @State private var selected = "Opere"
    @State private var search = ""
    private let categories = ["Opere", "Compositori", "Teatri", "Produzioni", "Festival"]

    var body: some View {
        NavigationStack {
            Group {
                if let guide = guideStore.guide {
                    List {
                        Text("Esplora")
                            .font(.system(.largeTitle, design: .serif).weight(.medium))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        GuideCategoryPicker(selected: $selected, categories: categories)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        if selected == "Produzioni" {
                            let events = guide.events.filter {
                                search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)
                            }
                            ForEach(events) { event in
                                NavigationLink { GuideEventDetailView(event: event) } label: { GuideEventRow(event: event) }
                            }
                        } else if selected == "Festival" {
                            ForEach(guide.festivals.filter {
                                search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)
                            }) { festival in
                                NavigationLink {
                                    GuideFestivalDetailView(festival: festival)
                                } label: {
                                    HStack {
                                        GuideArtworkView(artwork: guide.festivalImages[festival.id], height: 68)
                            .accessibilityHidden(true)
                                        VStack(alignment: .leading) {
                                            Text(festival.name).font(.headline)
                                            Text([festival.city, festival.edition].compactMap { $0 }.joined(separator: " · "))
                                                .font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        } else {
                            let type = selected == "Compositori" ? "composer" :
                                selected == "Teatri" ? "theatre" : "opera"
                            ForEach(guide.entities.filter {
                                $0.type == type && (search.isEmpty ||
                                    $0.title.localizedCaseInsensitiveContains(search))
                            }.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }) { entity in
                                NavigationLink {
                                    GuideEntityDetailView(entity: entity)
                                } label: {
                                    HStack {
                                        GuideArtworkView(artwork: guide.entityImages[entity.type + ":" + entity.id],
                                            height: 68)
                                            .accessibilityHidden(true)
                                        VStack(alignment: .leading) {
                                            Text(entity.title).font(.headline)
                                            if let subtitle = entity.subtitle {
                                                Text(subtitle).font(.caption).foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else {
                    ContentUnavailableView("Catalogo non disponibile", systemImage: "books.vertical")
                }
            }
            .navigationTitle("Esplora")
            .atlasBrandNavigation()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { GuideSettingsView() } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Impostazioni")
                }
            }
            .searchable(text: $search, prompt: "Cerca in Atlas")
        }
    }
}

struct GuideEntityDetailView: View {
    @EnvironmentObject private var store: AtlasStore
    @EnvironmentObject private var guideStore: AtlasGuideStore
    let entity: AtlasPublicEntity

    private var guide: AtlasGuide? { guideStore.guide }
    private var artwork: AtlasArtwork? { guide?.entityImages[entity.type + ":" + entity.id] }
    private var workEditorial: AtlasWorkEditorial? {
        entity.type == "opera" ? guide?.workEditorialByID[entity.id] : nil
    }
    private var venue: AtlasVenueProfile? {
        entity.type == "theatre" ? guide?.venueProfilesByID[entity.id] : nil
    }
    private var composer: AtlasComposerProfile? {
        entity.type == "composer" ? guide?.composerProfiles?[entity.id] : nil
    }

    private var relatedEvents: [AtlasGuideEvent] {
        guard let guide else { return [] }
        switch entity.type {
        case "opera":
            return guide.events.filter { $0.workIDs.contains(entity.id) }
        case "theatre":
            return guide.events.filter { $0.dates.contains(where: { $0.venueID == entity.id }) }
        case "composer":
            let workIDs = Set((store.catalog?.works ?? []).filter {
                $0.composer == entity.title
            }.map(\.id))
            return guide.events.filter { !$0.workIDs.allSatisfy { !workIDs.contains($0) } }
        default: return []
        }
    }

    var body: some View {
        List {
            Section {
                HStack(alignment: .top, spacing: 14) {
                    GuideArtworkView(artwork: artwork, height: 155)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(entity.title).font(.system(.title2, design: .serif).weight(.semibold))
                        if let subtitle = entity.subtitle { Text(subtitle).foregroundStyle(.secondary) }
                    }
                }
            }

            if let workEditorial {
                AtlasWorkEditorialSection(editorial: workEditorial)
            }

            if let composer {
                Section("Profilo") {
                    if let years = composer.years, !years.isEmpty {
                        LabeledContent("Vita", value: years)
                    }
                    if let birth = composer.birth, !birth.isEmpty {
                        LabeledContent("Nascita", value: birth)
                    }
                    if let death = composer.death, !death.isEmpty {
                        LabeledContent("Morte", value: death)
                    }
                    if let biography = composer.biography, !biography.isEmpty {
                        Text(biography).font(.body)
                    }
                    ForEach(Array((composer.sources ?? []).enumerated()), id: \.offset) { _, source in
                        if let url = verifiedURL(source.url) {
                            Link(source.label ?? "Fonte biografica", destination: url).font(.caption)
                        }
                    }
                }
            }

            if let venue {
                if let description = venue.description, !description.isEmpty {
                    Section("Il teatro") { Text(description) }
                }
                if let history = venue.history, !history.isEmpty {
                    Section("Storia del teatro") { Text(history) }
                }
                if let address = venue.address, !address.isEmpty {
                    Section("Indirizzo") {
                        Text([address, venue.city].filter { !$0.isEmpty }.joined(separator: ", "))
                        if let map = appleMapsURL(address: address, city: venue.city) {
                            Link(destination: map) {
                                Label("Apri in Mappe", systemImage: "map")
                                    .font(.subheadline.weight(.semibold))
                            }
                        }
                        if let website = verifiedURL(venue.website) {
                            Link("Sito del teatro", destination: website).font(.subheadline)
                        }
                    }
                }
            }

            if entity.type == "composer", let works = store.catalog?.works.filter({ $0.composer == entity.title }), !works.isEmpty {
                Section("Opere in Atlas") {
                    ForEach(works) { work in
                        if let workEntity = guide?.entities.first(where: { $0.type == "opera" && $0.id == work.id }) {
                            NavigationLink(work.title) { GuideEntityDetailView(entity: workEntity) }
                        } else {
                            Text(work.title)
                        }
                    }
                }
            }

            if !relatedEvents.isEmpty {
                Section(entity.type == "theatre" ? "Prossime produzioni" : "Prossime rappresentazioni") {
                    ForEach(relatedEvents) { event in
                        NavigationLink { GuideEventDetailView(event: event) } label: { GuideEventRow(event: event) }
                    }
                }
            }
            if let link = verifiedURL(entity.url) {
                Section { Link("Apri la scheda su Opera+ Atlas", destination: link) }
            }
            if artwork != nil {
                Section { ArtworkCreditsView(artwork: artwork) }
                    .listRowBackground(Color.clear)
            }
        }
        .navigationTitle(entity.type == "opera" ? "Opera" : entity.type == "theatre" ? "Teatro" : "Compositore")
        .navigationBarTitleDisplayMode(.inline)
        .atlasBrandNavigation()
        .scrollContentBackground(.hidden)
        .background(AtlasEditorialStyle.canvas)
        .toolbar {
            Button {
                let key = entity.type == "opera" ? "work" : entity.type == "theatre" ? "venue" : "composer"
                store.toggleFavorite(key, id: entity.id)
            } label: {
                Image(systemName: favorite ? "bookmark.fill" : "bookmark")
            }
            .accessibilityLabel(favorite ? "Rimuovi dai preferiti" : "Salva tra i preferiti")
        }
    }

    private var favorite: Bool {
        let key = entity.type == "opera" ? "work" : entity.type == "theatre" ? "venue" : "composer"
        return store.isFavorite(key, id: entity.id)
    }
}

private func appleMapsURL(address: String, city: String) -> URL? {
    var components = URLComponents()
    components.scheme = "https"
    components.host = "maps.apple.com"
    components.queryItems = [URLQueryItem(name: "q", value: [address, city].filter { !$0.isEmpty }.joined(separator: ", "))]
    return components.url
}

struct GuideFestivalDetailView: View {
    @EnvironmentObject private var guideStore: AtlasGuideStore
    @EnvironmentObject private var store: AtlasStore
    let festival: AtlasFestival

    var body: some View {
        List {
            Section {
                HStack(alignment: .top) {
                    GuideArtworkView(artwork: guideStore.guide?.festivalImages[festival.id], height: 150)
                    VStack(alignment: .leading) {
                        Text(festival.name).font(.title2).fontWeight(.semibold)
                        Text([festival.city, festival.edition].compactMap { $0 }.joined(separator: " · "))
                            .foregroundStyle(.secondary)
                    }
                }
                if let text = festival.description { Text(text) }
            }
            if let guide = guideStore.guide {
                let staged = Set(festival.staging_ids ?? [])
                let future = guide.events.filter { !staged.isDisjoint(with: $0.stagingIDs) }
                if !future.isEmpty {
                    Section("Rappresentazioni del festival") {
                        ForEach(future) { event in
                            NavigationLink { GuideEventDetailView(event: event) } label: {
                                GuideEventRow(event: event)
                            }
                        }
                    }
                }
            }
            if let source = verifiedURL(festival.official_url) {
                Section { Link("Sito ufficiale del festival", destination: source) }
            }
            if let artwork = guideStore.guide?.festivalImages[festival.id] {
                Section { ArtworkCreditsView(artwork: artwork) }
                    .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Festival")
        .atlasBrandNavigation()
        .toolbar {
            Button { store.toggleFavorite("festival", id: festival.id) } label: {
                Image(systemName: store.isFavorite("festival", id: festival.id) ? "bookmark.fill" : "bookmark")
            }
            .accessibilityLabel("Salva festival")
        }
    }
}

struct GuideFavoritesView: View {
    @EnvironmentObject private var store: AtlasStore
    @EnvironmentObject private var guideStore: AtlasGuideStore

    var body: some View {
        NavigationStack {
            Group {
                if let guide = guideStore.guide {
                    List {
                        Text("Preferiti")
                            .font(.system(.largeTitle, design: .serif).weight(.medium))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        Section("Spettacoli") {
                            ForEach(guide.events.filter { store.isFavorite("event", id: $0.id) }) { event in
                                NavigationLink { GuideEventDetailView(event: event) } label: { GuideEventRow(event: event) }
                            }
                        }
                        Section("Opere, compositori e teatri") {
                            ForEach(guide.entities.filter {
                                let key = $0.type == "opera" ? "work" :
                                    $0.type == "theatre" ? "venue" : "composer"
                                return ["opera", "theatre", "composer"].contains($0.type) &&
                                    store.isFavorite(key, id: $0.id)
                            }) { entity in
                                NavigationLink(entity.title) { GuideEntityDetailView(entity: entity) }
                            }
                        }
                        Section("Festival") {
                            ForEach(guide.festivals.filter { store.isFavorite("festival", id: $0.id) }) { festival in
                                NavigationLink(festival.name) { GuideFestivalDetailView(festival: festival) }
                            }
                        }
                    }
                } else {
                    ContentUnavailableView("Catalogo non disponibile", systemImage: "bookmark")
                }
            }
            .navigationTitle("Preferiti")
            .atlasBrandNavigation()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { GuideSettingsView() } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Impostazioni")
                }
            }
        }
    }
}

struct GuideSettingsView: View {
    @EnvironmentObject private var guideStore: AtlasGuideStore
    @AppStorage("atlas.preferredCity") private var city = "Tutta Italia"

    var body: some View {
        Form {
                Section("Preferenze") {
                    Picker("Città", selection: $city) {
                        Text("Tutta Italia").tag("Tutta Italia")
                        let cities = Set(guideStore.guide?.events.flatMap { $0.dates.map(\.city) } ?? [])
                        ForEach(cities.sorted(), id: \.self) { name in Text(name).tag(name) }
                    }
                }
                Section("Opera+ Atlas") {
                    if let reviewed = guideStore.guide?.reviewedOn {
                        LabeledContent("Catalogo revisionato", value: reviewed)
                    }
                    Text("App gratuita e senza pubblicità. I preferiti sono salvati soltanto sull'iPhone.")
                        .font(.footnote).foregroundStyle(.secondary)
                    NavigationLink {
                        AtlasAppPrivacyView()
                    } label: {
                        Label("Privacy dell’app", systemImage: "hand.raised")
                    }
                }
            }
            .navigationTitle("Impostazioni")
            .navigationBarTitleDisplayMode(.inline)
            .atlasBrandNavigation()
    }
}

private func verifiedURL(_ value: String?) -> URL? {
    guard let value, let url = URL(string: value),
          url.scheme == "https", url.host != nil else { return nil }
    return url
}
