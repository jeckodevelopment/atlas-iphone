import Foundation
import CryptoKit

struct AtlasFeedClient {
    private let base = URL(string: "https://raw.githubusercontent.com/jeckodevelopment/opera-atlas/main/public/catalog/v2/")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func load() async throws -> AtlasCatalog {
        let manifestData = try await get(base.appending(path: "manifest.json"))
        let manifest = try JSONDecoder().decode(AtlasManifest.self, from: manifestData)
        guard manifest.schema_version == 2,
              Set(manifest.files.keys).isSuperset(of: ["works", "venues", "stagings", "performances"]) else {
            throw AtlasError.invalidManifest
        }

        async let worksTask: AtlasWorksFeed = channel("works", manifest: manifest)
        async let venuesTask: AtlasVenuesFeed = channel("venues", manifest: manifest)
        async let stagingsTask: AtlasStagingsFeed = channel("stagings", manifest: manifest)
        async let performancesTask: AtlasPerformancesFeed = channel("performances", manifest: manifest)
        let (works, venues, stagings, performances) =
            try await (worksTask, venuesTask, stagingsTask, performancesTask)
        guard works.schema_version == 2, venues.schema_version == 2,
              stagings.schema_version == 2, performances.schema_version == 2,
              works.works.count == manifest.files["works"]?.count,
              venues.venues.count == manifest.files["venues"]?.count,
              stagings.stagings.count == manifest.files["stagings"]?.count,
              performances.performances.count == manifest.files["performances"]?.count else {
            throw AtlasError.invalidCatalog
        }
        let catalog = AtlasCatalog(
            reviewedOn: manifest.reviewed_on,
            works: works.works, venues: venues.venues,
            stagings: stagings.stagings, performances: performances.performances
        )
        try catalog.validate()
        return catalog
    }

    private func channel<T: Decodable>(_ key: String, manifest: AtlasManifest) async throws -> T {
        guard let file = manifest.files[key],
              file.path.range(of: #"^data/[a-z0-9.-]+\.json$"#, options: .regularExpression) != nil,
              file.sha256.range(of: #"^[0-9a-f]{64}$"#, options: .regularExpression) != nil,
              file.count >= 0 else {
            throw AtlasError.invalidManifest
        }
        let data = try await get(base.appending(path: file.path))
        guard Self.digest(data) == file.sha256 else {
            throw AtlasError.untrustedData
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func get(_ url: URL) async throws -> Data {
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

    static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}

private struct CacheEnvelope: Codable {
    let sha256: String
    let payload: Data
}

enum AtlasCache {
    private static var url: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appending(path: "atlas-verified-snapshot.json")
    }

    static func read() -> AtlasCatalog? {
        guard let url, let bytes = try? Data(contentsOf: url),
              bytes.count <= 20 * 1_024 * 1_024,
              let envelope = try? JSONDecoder().decode(CacheEnvelope.self, from: bytes),
              envelope.sha256 == AtlasFeedClient.digest(envelope.payload),
              let catalog = try? JSONDecoder().decode(AtlasCatalog.self, from: envelope.payload),
              (try? catalog.validate()) != nil else {
            return nil
        }
        return catalog
    }

    static func save(_ catalog: AtlasCatalog) throws {
        guard let url else { return }
        let payload = try JSONEncoder().encode(catalog)
        let envelope = CacheEnvelope(sha256: AtlasFeedClient.digest(payload), payload: payload)
        try JSONEncoder().encode(envelope).write(to: url, options: [.atomic])
    }
}
