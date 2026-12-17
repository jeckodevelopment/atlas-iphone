import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            InScenaView()
                .tabItem { Label("In scena", systemImage: "calendar") }
            ExploreView()
                .tabItem { Label("Esplora", systemImage: "magnifyingglass") }
            FavoritesView()
                .tabItem { Label("Preferiti", systemImage: "heart") }
            SettingsView()
                .tabItem { Label("Impostazioni", systemImage: "gearshape") }
        }
        .tint(Color(red: 0.40, green: 0.08, blue: 0.20))
    }
}

struct InScenaView: View {
    @EnvironmentObject private var store: AtlasStore
    @AppStorage("atlas.preferredCity") private var city = "Tutta Italia"
    @State private var query = ""
    @State private var days = 30

    private var results: [AtlasShow] {
        let shows = store.catalog?.upcomingShows() ?? []
        let until = AtlasDates.daysFromToday(days)
        return shows.filter {
            (city == "Tutta Italia" || $0.venue.city == city) &&
            $0.nextDate <= until &&
            (query.isEmpty || [$0.work.title, $0.work.composer, $0.venue.name, $0.venue.city]
                .contains(where: { $0.localizedCaseInsensitiveContains(query) }))
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let catalog = store.catalog {
                    List {
                        if store.offline {
                            Section {
                                Label("Stai consultando una copia salvata. Gli spettacoli potrebbero essere cambiati.", systemImage: "wifi.slash")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Section {
                            Picker("Città", selection: $city) {
                                Text("Tutta Italia").tag("Tutta Italia")
                                ForEach(Array(Set(catalog.venues.map(\.city))).sorted(), id: \.self) { name in
                                    Text(name).tag(name)
                                }
                            }
                            Picker("Periodo", selection: $days) {
                                Text("Prossimi 30 giorni").tag(30)
                                Text("Prossimi 90 giorni").tag(90)
                                Text("Prossimi 365 giorni").tag(365)
                            }
                        }
                        Section("Produzioni in scena · \(results.count)") {
                            if results.isEmpty {
                                ContentUnavailableView.search(text: query)
                            } else {
                                ForEach(results) { show in
                                    NavigationLink {
                                        ShowDetailView(show: show)
                                    } label: {
                                        ShowRow(show: show)
                                    }
                                }
                            }
                        }
                    }
                } else if store.loading {
                    ProgressView("Caricamento del catalogo…")
                } else {
                    ContentUnavailableView("Catalogo non disponibile", systemImage: "wifi.exclamationmark",
                                           description: Text(store.message ?? "Controlla la connessione."))
                }
            }
            .navigationTitle("In scena")
            .searchable(text: $query, prompt: "Opera, compositore o teatro")
            .toolbar {
                Button {
                    Task { await store.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(store.loading)
                .accessibilityLabel("Aggiorna catalogo")
            }
        }
    }
}

struct ShowRow: View {
    let show: AtlasShow

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 9)
                .fill(Color(red: 0.93, green: 0.88, blue: 0.86))
                .frame(width: 62, height: 72)
                .overlay {
                    Image(systemName: "theatermasks")
                        .foregroundStyle(Color(red: 0.40, green: 0.08, blue: 0.20))
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(show.work.title).font(.headline)
                Text(show.work.composer).font(.subheadline).foregroundStyle(.secondary)
                Text("\(show.venue.name) · \(show.venue.city)").font(.caption)
                Label(AtlasDates.label(show.nextDate), systemImage: "calendar")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ShowDetailView: View {
    @EnvironmentObject private var store: AtlasStore
    let show: AtlasShow

    private var atlasURL: URL? {
        guard let path = show.staging.url, path.hasPrefix("/"), !path.hasPrefix("//") else { return nil }
        return URL(string: "https://opera.plus/atlas" + path)
    }

    var body: some View {
        List {
            Section {
                Text(show.work.title).font(.largeTitle).fontWeight(.semibold)
                Text(show.work.composer).foregroundStyle(.secondary)
                Label(show.venue.name, systemImage: "building.columns")
                Label(show.venue.city, systemImage: "mappin")
            }
            Section("Rappresentazioni") {
                ForEach(show.performances) { performance in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(AtlasDates.label(performance.local_date)).font(.headline)
                        Text(performance.timeLabel).foregroundStyle(.secondary)
                        if let source = secureURL(performance.source_url ?? show.staging.source_url) {
                            Link("Fonte ufficiale", destination: source)
                                .font(.subheadline)
                        }
                    }
                    .padding(.vertical, 3)
                }
            }
            if let atlasURL {
                Section {
                    Link("Apri la scheda su Opera+ Atlas", destination: atlasURL)
                }
            }
        }
        .navigationTitle("Produzione")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                store.toggleFavorite("staging", id: show.id)
            } label: {
                Image(systemName: store.isFavorite("staging", id: show.id) ? "heart.fill" : "heart")
            }
            .accessibilityLabel(store.isFavorite("staging", id: show.id) ? "Rimuovi dai preferiti" : "Aggiungi ai preferiti")
        }
    }
}

struct ExploreView: View {
    @EnvironmentObject private var store: AtlasStore
    @State private var category = "Opere"
    @State private var query = ""

    var body: some View {
        NavigationStack {
            Group {
                if let catalog = store.catalog {
                    List {
                        Picker("Esplora", selection: $category) {
                            Text("Opere").tag("Opere")
                            Text("Compositori").tag("Compositori")
                            Text("Teatri").tag("Teatri")
                        }
                        .pickerStyle(.segmented)

                        switch category {
                        case "Compositori":
                            ForEach(Array(Set(catalog.works.map(\.composer))).sorted().filter {
                                query.isEmpty || $0.localizedCaseInsensitiveContains(query)
                            }, id: \.self) { composer in
                                NavigationLink(composer) {
                                    ComposerDetailView(composer: composer, catalog: catalog)
                                }
                            }
                        case "Teatri":
                            ForEach(catalog.venues.sorted(by: { $0.name < $1.name }).filter {
                                query.isEmpty || [$0.name, $0.city].contains(where: { $0.localizedCaseInsensitiveContains(query) })
                            }) { venue in
                                NavigationLink {
                                    VenueDetailView(venue: venue, catalog: catalog)
                                } label: {
                                    VStack(alignment: .leading) {
                                        Text(venue.display_name ?? venue.name).font(.headline)
                                        Text(venue.city).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        default:
                            ForEach(catalog.works.sorted(by: { $0.title < $1.title }).filter {
                                query.isEmpty || [$0.title, $0.composer].contains(where: { $0.localizedCaseInsensitiveContains(query) })
                            }) { work in
                                NavigationLink {
                                    WorkDetailView(work: work, catalog: catalog)
                                } label: {
                                    VStack(alignment: .leading) {
                                        Text(work.title).font(.headline)
                                        Text(work.composer).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                } else {
                    ContentUnavailableView("Nessun catalogo caricato", systemImage: "books.vertical")
                }
            }
            .navigationTitle("Esplora")
            .searchable(text: $query, prompt: "Cerca in Atlas")
        }
    }
}

struct WorkDetailView: View {
    @EnvironmentObject private var store: AtlasStore
    let work: AtlasWork
    let catalog: AtlasCatalog

    var body: some View {
        List {
            Section {
                Text(work.title).font(.title).fontWeight(.semibold)
                Text(work.composer).foregroundStyle(.secondary)
            }
            Section("Prossime produzioni") {
                ForEach(catalog.upcomingShows().filter { $0.work.id == work.id }) { show in
                    NavigationLink { ShowDetailView(show: show) } label: { ShowRow(show: show) }
                }
            }
        }
        .navigationTitle("Opera")
        .toolbar {
            Button {
                store.toggleFavorite("work", id: work.id)
            } label: {
                Image(systemName: store.isFavorite("work", id: work.id) ? "heart.fill" : "heart")
            }
            .accessibilityLabel("Salva opera")
        }
    }
}

struct VenueDetailView: View {
    @EnvironmentObject private var store: AtlasStore
    let venue: AtlasVenue
    let catalog: AtlasCatalog

    var body: some View {
        List {
            Section {
                Text(venue.display_name ?? venue.name).font(.title).fontWeight(.semibold)
                Text(venue.city).foregroundStyle(.secondary)
            }
            Section("Prossime produzioni") {
                ForEach(catalog.upcomingShows().filter { $0.venue.id == venue.id }) { show in
                    NavigationLink { ShowDetailView(show: show) } label: { ShowRow(show: show) }
                }
            }
        }
        .navigationTitle("Teatro")
        .toolbar {
            Button {
                store.toggleFavorite("venue", id: venue.id)
            } label: {
                Image(systemName: store.isFavorite("venue", id: venue.id) ? "heart.fill" : "heart")
            }
            .accessibilityLabel("Salva teatro")
        }
    }
}

struct ComposerDetailView: View {
    let composer: String
    let catalog: AtlasCatalog

    var body: some View {
        List {
            Section("Opere") {
                ForEach(catalog.works.filter { $0.composer == composer }) { work in
                    NavigationLink(work.title) { WorkDetailView(work: work, catalog: catalog) }
                }
            }
        }
        .navigationTitle(composer)
    }
}

struct FavoritesView: View {
    @EnvironmentObject private var store: AtlasStore

    var body: some View {
        NavigationStack {
            Group {
                if let catalog = store.catalog {
                    List {
                        Section("Opere") {
                            ForEach(catalog.works.filter { store.isFavorite("work", id: $0.id) }) { work in
                                NavigationLink(work.title) { WorkDetailView(work: work, catalog: catalog) }
                            }
                        }
                        Section("Teatri") {
                            ForEach(catalog.venues.filter { store.isFavorite("venue", id: $0.id) }) { venue in
                                NavigationLink(venue.display_name ?? venue.name) { VenueDetailView(venue: venue, catalog: catalog) }
                            }
                        }
                        Section("Produzioni in scena") {
                            ForEach(catalog.upcomingShows().filter { store.isFavorite("staging", id: $0.id) }) { show in
                                NavigationLink { ShowDetailView(show: show) } label: { ShowRow(show: show) }
                            }
                        }
                    }
                } else {
                    ContentUnavailableView("Nessun catalogo caricato", systemImage: "heart")
                }
            }
            .navigationTitle("Preferiti")
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: AtlasStore
    @AppStorage("atlas.preferredCity") private var city = "Tutta Italia"

    var body: some View {
        NavigationStack {
            Form {
                Section("Esplora") {
                    Picker("Città predefinita", selection: $city) {
                        Text("Tutta Italia").tag("Tutta Italia")
                        ForEach(Array(Set(store.catalog?.venues.map(\.city) ?? [])).sorted(), id: \.self) { name in
                            Text(name).tag(name)
                        }
                    }
                }
                Section("Informazioni") {
                    if let reviewed = store.catalog?.reviewedOn {
                        LabeledContent("Catalogo verificato", value: reviewed)
                    }
                    Text("I preferiti restano su questo dispositivo. Nessun account o tracciamento pubblicitario.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Link("Informativa privacy Atlas", destination: URL(string: "https://opera.plus/atlas/privacy.html")!)
                }
            }
            .navigationTitle("Impostazioni")
        }
    }
}

private func secureURL(_ value: String?) -> URL? {
    guard let value, let url = URL(string: value),
          url.scheme == "https", url.host != nil else { return nil }
    return url
}
