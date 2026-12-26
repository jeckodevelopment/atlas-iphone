import Foundation
import Combine

struct AtlasGuideLoader {
    private let origin = URL(string: "https://raw.githubusercontent.com/jeckodevelopment/opera-atlas/main/public/")!
    private let siteOrigin = URL(string: "https://raw.githubusercontent.com/jeckodevelopment/opera-atlas/main/site/")!
    private let repositoryOrigin = URL(string: "https://raw.githubusercontent.com/jeckodevelopment/opera-atlas/main/")!
    private let session: URLSession

    init(session: URLSession = .shared) { self.session = session }

    private func get(_ url: URL) async throws -> Data {
        guard url.scheme == "https" else { throw AtlasError.invalidResponse }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200,
              data.count <= 12 * 1_024 * 1_024 else {
            throw AtlasError.invalidResponse
        }
        return data
    }

    private func decode<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        let data = try await get(origin.appending(path: path))
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func decodeSite<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        let data = try await get(siteOrigin.appending(path: path))
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func decodeRepository<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        let data = try await get(repositoryOrigin.appending(path: path))
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func localization() async -> AtlasLocalizedFeed? {
        // Atlas's published image-resolution registry is additive and optional.
        // On a cache miss the official artwork feeds remain available.
        guard let url = URL(string: "https://opera.plus/atlas/media-local-resolutions.json"),
              let data = try? await get(url),
              let local = try? JSONDecoder().decode(AtlasLocalizedFeed.self, from: data),
              local.schema_version == 1 else { return nil }
        return local
    }

    func load(catalog: AtlasCatalog) async throws -> AtlasGuide {
        async let programTask: AtlasProgramFeed = decode("catalog/programs.json", as: AtlasProgramFeed.self)
        async let groupsTask: AtlasGroupsFeed = decode("catalog/v2/production-groups.json", as: AtlasGroupsFeed.self)
        async let festivalTask: AtlasFestivalFeed = decode("catalog/v2/festival-index.json", as: AtlasFestivalFeed.self)
        async let entitiesTask: AtlasEntitiesFeed = decode("integrations/v1/entities.json", as: AtlasEntitiesFeed.self)
        async let posterTask: AtlasPostersFeed = decode("catalog/work-posters.json", as: AtlasPostersFeed.self)
        async let localTask = localization()
        async let editorialTask = try? decode("catalog/work-editorial.json", as: AtlasWorkEditorialFeed.self)
        async let venueDirectoryTask = try? decode("catalog/venue-directory.json", as: AtlasVenueDirectoryFeed.self)
        async let composerProfilesTask = try? decodeSite("composer-profiles.json", as: AtlasComposerProfilesFeed.self)
        async let composerMediaTask = try? decodeRepository("data/composer-local-media.json", as: AtlasComposerMediaFeed.self)

        let (programs, groups, festivals, entities, posters, localized,
             editorial, venueDirectory, composerProfiles, composerMedia) =
            try await (programTask, groupsTask, festivalTask, entitiesTask, posterTask, localTask,
                       editorialTask, venueDirectoryTask, composerProfilesTask, composerMediaTask)

        guard programs.schema_version == 1, groups.schema_version == 1,
              festivals.schema_version == 1, entities.schema_version == 1,
              posters.schema_version == 2,
              Set(programs.programs.map(\.id)).count == programs.programs.count,
              Set(groups.groups.map(\.id)).count == groups.groups.count,
              Set(entities.entities.map { $0.type + ":" + $0.id }).count == entities.entities.count
        else { throw AtlasError.invalidCatalog }

        return AtlasGuideAssembler.assemble(catalog: catalog,
            programs: programs.programs, groups: groups.groups,
            festivals: festivals.festivals, entities: entities.entities,
            posters: posters.works, localized: localized,
            workEditorial: editorial?.schema_version == 1 ? editorial?.works ?? [] : [],
            composerProfiles: composerProfiles?.schema_version == 1 ? composerProfiles?.profiles ?? [:] : [:],
            venueProfiles: venueDirectory?.schema_version == 1 ? venueDirectory?.venues ?? [] : [],
            composerPortraits: composerMedia?.schema_version == 1 ? composerMedia?.portraits ?? [:] : [:])
    }
}

private struct AtlasGuideEnvelope: Codable {
    let digest: String
    let snapshot: Data
}

enum AtlasGuideCache {
    private static var url: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appending(path: "atlas-guide-snapshot.json")
    }
    static func read() -> AtlasGuide? {
        guard let url, let data = try? Data(contentsOf: url), data.count < 15 * 1_024 * 1_024,
              let envelope = try? JSONDecoder().decode(AtlasGuideEnvelope.self, from: data),
              envelope.digest == AtlasFeedClient.digest(envelope.snapshot),
              let guide = try? JSONDecoder().decode(AtlasGuide.self, from: envelope.snapshot)
        else { return nil }
        return guide
    }
    static func save(_ guide: AtlasGuide) {
        guard let url, let snapshot = try? JSONEncoder().encode(guide),
              let data = try? JSONEncoder().encode(AtlasGuideEnvelope(
                digest: AtlasFeedClient.digest(snapshot), snapshot: snapshot))
        else { return }
        try? data.write(to: url, options: [.atomic])
    }
}

@MainActor
final class AtlasGuideStore: ObservableObject {
    @Published private(set) var guide: AtlasGuide? = AtlasGuideCache.read()
    @Published private(set) var isLoading = false
    @Published private(set) var offlineMessage: String?

    func refresh(catalog: AtlasCatalog) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await AtlasGuideLoader().load(catalog: catalog)
            guide = loaded
            offlineMessage = nil
            AtlasGuideCache.save(loaded)
        } catch {
            if guide != nil {
                offlineMessage = "Aggiornamento delle informazioni aggiuntive non riuscito. Alcuni contenuti potrebbero non essere aggiornati."
            } else {
                offlineMessage = "Impossibile caricare programmi, festival e immagini di Atlas."
            }
        }
    }
}
