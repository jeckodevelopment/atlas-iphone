import Foundation

struct AtlasManifest: Decodable {
    let schema_version: Int
    let reviewed_on: String
    let files: [String: AtlasManifestFile]
}

struct AtlasManifestFile: Decodable {
    let path: String
    let sha256: String
    let count: Int
}

struct AtlasWork: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let composer: String
    let route_slug: String?
}

struct AtlasVenue: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let display_name: String?
    let city: String
    let region: String?
}

struct AtlasStaging: Codable, Identifiable, Hashable {
    let id: String
    let work_id: String
    let venue_id: String
    let url: String?
    let source_url: String?
    let season: String?
}

struct AtlasPerformance: Codable, Identifiable, Hashable {
    let id: String
    let staging_id: String
    let local_date: String
    let starts_at: String?
    let time_known: Bool?
    let status: String?
    let source_url: String?
    // Populated only when the canonical public feed provides an explicit booking URL.
    var ticket_url: String? = nil

    var isCancelled: Bool {
        ["cancelled", "canceled"].contains(status?.lowercased() ?? "")
    }

    var timeLabel: String {
        guard time_known == true, let starts_at, starts_at.count >= 16 else {
            return "Orario da confermare"
        }
        let start = starts_at.index(starts_at.startIndex, offsetBy: 11)
        let end = starts_at.index(start, offsetBy: 5)
        return "Ore " + String(starts_at[start..<end])
    }
}

struct AtlasWorksFeed: Decodable {
    let schema_version: Int
    let works: [AtlasWork]
}

struct AtlasVenuesFeed: Decodable {
    let schema_version: Int
    let venues: [AtlasVenue]
}

struct AtlasStagingsFeed: Decodable {
    let schema_version: Int
    let stagings: [AtlasStaging]
}

struct AtlasPerformancesFeed: Decodable {
    let schema_version: Int
    let performances: [AtlasPerformance]
}

struct AtlasShow: Identifiable {
    let staging: AtlasStaging
    let work: AtlasWork
    let venue: AtlasVenue
    let performances: [AtlasPerformance]

    var id: String { staging.id }
    var nextDate: String { performances.first?.local_date ?? "" }
}

struct AtlasCatalog: Codable {
    let reviewedOn: String
    let works: [AtlasWork]
    let venues: [AtlasVenue]
    let stagings: [AtlasStaging]
    let performances: [AtlasPerformance]

    func validate() throws {
        guard !works.isEmpty, !venues.isEmpty,
              Set(works.map(\.id)).count == works.count,
              Set(venues.map(\.id)).count == venues.count,
              Set(stagings.map(\.id)).count == stagings.count,
              Set(performances.map(\.id)).count == performances.count else {
            throw AtlasError.invalidCatalog
        }
        let workIDs = Set(works.map(\.id))
        let venueIDs = Set(venues.map(\.id))
        let stagingIDs = Set(stagings.map(\.id))
        guard stagings.allSatisfy({ workIDs.contains($0.work_id) && venueIDs.contains($0.venue_id) }),
              performances.allSatisfy({ stagingIDs.contains($0.staging_id) && AtlasDates.isValid($0.local_date) }) else {
            throw AtlasError.invalidCatalog
        }
    }

    func upcomingShows(from date: String = AtlasDates.today) -> [AtlasShow] {
        let worksByID = Dictionary(uniqueKeysWithValues: works.map { ($0.id, $0) })
        let venuesByID = Dictionary(uniqueKeysWithValues: venues.map { ($0.id, $0) })
        let future = performances.filter { !$0.isCancelled && $0.local_date >= date }
        let byStaging = Dictionary(grouping: future, by: \.staging_id)
        return stagings.compactMap { staging in
            guard let work = worksByID[staging.work_id],
                  let venue = venuesByID[staging.venue_id],
                  let dates = byStaging[staging.id], !dates.isEmpty else { return nil }
            let sorted = dates.sorted { ($0.local_date, $0.starts_at ?? "") < ($1.local_date, $1.starts_at ?? "") }
            return AtlasShow(staging: staging, work: work, venue: venue, performances: sorted)
        }
        .sorted { ($0.nextDate, $0.work.title) < ($1.nextDate, $1.work.title) }
    }
}

enum AtlasDates {
    static let timezone = TimeZone(identifier: "Europe/Rome")!

    static var today: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timezone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    static func isValid(_ value: String) -> Bool {
        guard value.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil else { return false }
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withFullDate]
        return parser.date(from: value) != nil
    }

    static func label(_ value: String) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = timezone
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: value) else { return value }
        let output = DateFormatter()
        output.locale = Locale(identifier: "it_IT")
        output.timeZone = timezone
        output.dateFormat = "d MMM yyyy"
        return output.string(from: date)
    }
}

enum AtlasError: Error, LocalizedError {
    case invalidManifest
    case invalidCatalog
    case untrustedData
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidManifest: "Manifest del catalogo non valido."
        case .invalidCatalog: "Dati del catalogo non coerenti."
        case .untrustedData: "Verifica di integrità dei dati non riuscita."
        case .invalidResponse: "Impossibile scaricare il catalogo."
        }
    }
}
