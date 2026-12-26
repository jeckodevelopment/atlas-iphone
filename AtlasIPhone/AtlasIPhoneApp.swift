import SwiftUI

@main
struct AtlasIPhoneApp: App {
    @StateObject private var store = AtlasStore()
    @StateObject private var guideStore = AtlasGuideStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if guideStore.guide == nil,
                   guideStore.offlineMessage == nil,
                   store.message == nil {
                    AtlasLaunchView()
                } else {
                    GuideRootView()
                }
            }
            .environmentObject(store)
            .environmentObject(guideStore)
            .task {
                await store.refresh()
                if let catalog = store.catalog {
                    await guideStore.refresh(catalog: catalog)
                }
            }
        }
    }
}

struct AtlasLaunchView: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Image("AtlasLaunch").resizable().scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height).clipped()
                LinearGradient(
                    colors: [.black.opacity(0.10), AtlasEditorialStyle.brand.opacity(0.55), .black.opacity(0.78)],
                    startPoint: .top, endPoint: .bottom
                )
                VStack(spacing: 18) {
                    Spacer()
                    Image("AtlasLogo").resizable().scaledToFit()
                        .frame(width: min(proxy.size.width * 0.62, 260), height: 82)
                        .accessibilityLabel("Opera+ Atlas")
                    Text("LA LIRICA, DA VICINO")
                        .font(.system(.caption, design: .serif).weight(.semibold))
                        .tracking(2.4).foregroundStyle(.white.opacity(0.92))
                    Spacer()
                    ProgressView().tint(AtlasEditorialStyle.gold)
                    Text("Caricamento di Atlas…")
                        .font(.footnote.weight(.medium)).foregroundStyle(.white)
                    Spacer().frame(height: 34)
                }
                .padding(.horizontal, 28)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }
}

@MainActor
final class AtlasStore: ObservableObject {
    @Published private(set) var catalog: AtlasCatalog? = AtlasCache.read()
    @Published private(set) var loading = false
    @Published private(set) var offline = false
    @Published private(set) var message: String?
    @Published private(set) var favorites: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "atlas.favorites") ?? [])

    func refresh() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        do {
            let result = try await AtlasFeedClient().load()
            catalog = result
            offline = false
            message = nil
            try? AtlasCache.save(result)
        } catch {
            offline = catalog != nil
            message = catalog == nil ? "Catalogo non disponibile. Riprova più tardi." :
                "Connessione non disponibile: stai consultando una copia salvata del catalogo."
        }
    }

    func isFavorite(_ kind: String, id: String) -> Bool {
        favorites.contains(kind + ":" + id)
    }

    func toggleFavorite(_ kind: String, id: String) {
        let key = kind + ":" + id
        if favorites.contains(key) { favorites.remove(key) } else { favorites.insert(key) }
        UserDefaults.standard.set(Array(favorites).sorted(), forKey: "atlas.favorites")
    }
}
