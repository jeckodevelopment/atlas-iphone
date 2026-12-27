import Foundation

// Additive public catalog companions. Canonical identities are never generated from titles.
struct AtlasProgramFeed: Decodable {
    let schema_version: Int
    let programs: [AtlasProgram]
}

struct AtlasProgram: Decodable {
    let id: String
    let title: String
    let components: [AtlasProgramComponent]
    let venue: String
    let municipality: String
    let source_url: String?
    let performances: [AtlasProgramDate]
    var artwork: AtlasProgramArtwork? = nil
}
struct AtlasProgramArtwork: Decodable {
    let image_url: String?
    let source_url: String?
    let alt: String?
    let credit: String?
    let license: String?
    let kind: String?
}
struct AtlasProgramComponent: Decodable {
    let title: String
    let composer: String?
    let work_id: String?
    let legacy_staging_id: String?
}
struct AtlasProgramDate: Decodable {
    let id: String
    let local_date: String
    let starts_at: String?
    let legacy_performance_ids: [String]?
    var ticket_url: String? = nil
}
struct AtlasGroupsFeed: Decodable {
    let schema_version: Int
    let groups: [AtlasProductionGroup]
}
struct AtlasProductionGroup: Decodable {
    let id: String
    let work_id: String
    let name: String
    let staging_ids: [String]
    let official_source: String?
}
struct AtlasFestivalFeed: Decodable {
    let schema_version: Int
    let festivals: [AtlasFestival]
}
struct AtlasFestival: Codable, Identifiable {
    let id: String
    let name: String
    let festival_id: String?
    let edition: String?
    let city: String?
    let description: String?
    let official_url: String?
    let staging_ids: [String]?
    let photo_file: String?
    let photo_source_url: String?
    let photo_credit: String?
    let photo_alt: String?
}
struct AtlasPublicImage: Codable {
    let url: String?
    let alt: String?
    let credit: String?
    let license: String?
    let source_url: String?
    let license_url: String?
    let usage: String?
    let rights_status: String?
}
struct AtlasPublicEntity: Codable, Identifiable {
    let id: String
    let type: String
    let title: String
    let subtitle: String?
    let url: String?
    let image: AtlasPublicImage?
    let fallback_image: AtlasPublicImage?
    let editorial_image: AtlasPublicImage?
    let work_ids: [String]?
}
struct AtlasEntitiesFeed: Decodable {
    let schema_version: Int
    let entities: [AtlasPublicEntity]
}
struct AtlasPoster: Decodable {
    let work_id: String?
    let image_url: String?
    let source_url: String?
    let alt: String?
    let credit: String?
    let license: String?
}
struct AtlasPostersFeed: Decodable {
    let schema_version: Int
    let works: [String: AtlasPoster]
}
struct AtlasLocalizedImage: Decodable {
    let path: String?
    let alt: String?
    let credit: String?
    let source_url: String?
    let license: String?
    let license_url: String?
}
struct AtlasLocalizedFeed: Decodable {
    let schema_version: Int
    let works: [String: AtlasLocalizedImage]?
    let commons: [String: AtlasLocalizedImage]?
}

struct AtlasWorkEditorialFeed: Decodable {
    let schema_version: Int
    let works: [AtlasWorkEditorial]
}
struct AtlasWorkEditorial: Codable, Identifiable {
    let work_id: String
    let title: String
    let composer: String?
    let synopsis: String?
    let history: AtlasWorkHistory?
    var id: String { work_id }
}
struct AtlasWorkHistory: Codable {
    let librettist: String?
    let premiere_year: Int?
    let premiere_venue: String?
    let premiere_city: String?
    let sources: [String]?
}
struct AtlasComposerProfilesFeed: Decodable {
    let schema_version: Int
    let profiles: [String: AtlasComposerProfile]
}
struct AtlasComposerMediaFeed: Decodable {
    let schema_version: Int
    let portraits: [String: AtlasComposerPortrait]
}
struct AtlasComposerPortrait: Decodable {
    let url: String?
    let path: String?
    let alt: String?
    let credit: String?
    let license: String?
    let source_url: String?
}
struct AtlasComposerProfile: Codable {
    let years: String?
    let birth: String?
    let death: String?
    let biography: String?
    let sources: [AtlasEditorialSource]?
}
struct AtlasEditorialSource: Codable {
    let label: String?
    let url: String?
}
struct AtlasVenueDirectoryFeed: Decodable {
    let schema_version: Int
    let reviewed_on: String?
    let venues: [AtlasVenueProfile]
}
struct AtlasVenueProfile: Codable, Identifiable {
    let id: String
    let canonical_venue_id: String?
    let name: String
    let city: String
    let region: String?
    let address: String?
    let description: String?
    let history: String?
    let website: String?
    let source_url: String?
    let photo_file: String?
    let photo_url: String?
    let photo_source_url: String?
    let photo_credit: String?
    let photo_license: String?
    let photo_alt: String?
}

struct AtlasArtwork: Codable {
    let url: String
    let alt: String
    let credit: String?
    let license: String?
    let sourceURL: String?

    /// Returns an attribution only when the field contains a usable credit, not a rights-status note.
    var inlineAttribution: String? {
        guard let credit = credit?.trimmingCharacters(in: .whitespacesAndNewlines),
              !credit.isEmpty else { return nil }
        let statusTerms = [
            "reuse rights not established", "reuse_not_established", "rights not established",
            "rights reserved", "diritti riservati", "diritti non specificati",
            "rights not specified", "non verificat", "non accertat",
            "nessuna licenza dichiarata", "nessuna licenza libera",
            "nessuna licenza di riproduzione accertata", "press material",
            "press and media use", "reproduction terms"
        ]
        let normalized = credit.lowercased()
        return statusTerms.contains(where: normalized.contains) ? nil : credit
    }

    /// Some Atlas records carry source-specific conditions or explicitly unresolved reuse rights.
    /// Their attribution is shown on the page that uses the image.
    var requiresInlineCredit: Bool {
        let metadata = [credit, license].compactMap { $0?.lowercased() }.joined(separator: " ")
        let markers = [
            "reuse rights not established",
            "reuse_not_established",
            "rights not established",
            "rights reserved",
            "diritti riservati",
            "diritti non specificati",
            "rights not specified",
            "non verificat",
            "non accertat",
            "nessuna licenza dichiarata",
            "nessuna licenza libera",
            "non licenza libera",
            "press material",
            "press and media use",
            "reproduction terms",
            "uso editoriale su opera+ atlas"
        ]
        return markers.contains { metadata.contains($0) }
    }

    static func allowedURL(_ value: String?) -> String? {
        guard let value else { return nil }
        if value.hasPrefix("/atlas/assets/images/") && !value.contains("..") {
            return "https://opera.plus" + value
        }
        guard let url = URL(string: value),
              url.scheme == "https", url.host != nil else { return nil }
        return value
    }

    init?(url: String?, alt: String?, credit: String?, license: String?, sourceURL: String?) {
        guard let url = Self.allowedURL(url) else { return nil }
        self.url = url
        self.alt = alt ?? "Immagine dal catalogo Opera+ Atlas"
        self.credit = credit
        self.license = license
        self.sourceURL = sourceURL
    }
}

struct AtlasGuideDate: Codable, Identifiable {
    let id: String
    let localDate: String
    let startsAt: String?
    let venueName: String
    let city: String
    let venueID: String?
    let sourceURL: String?
    var ticketURL: String? = nil

    var timeLabel: String {
        guard let startsAt, startsAt.count >= 16 else { return "Orario da confermare" }
        let start = startsAt.index(startsAt.startIndex, offsetBy: 11)
        let end = startsAt.index(start, offsetBy: 5)
        return "Ore " + String(startsAt[start..<end])
    }
}
struct AtlasGuideEvent: Codable, Identifiable {
    let id: String
    let title: String
    let composer: String?
    let category: String // program | group | staging
    let workIDs: [String]
    let stagingIDs: [String]
    let dates: [AtlasGuideDate]
    let detailURL: String?
    let artwork: AtlasArtwork?

    var nextDate: String { dates.first?.localDate ?? "" }
    var location: String {
        let venues = Set(dates.map { $0.venueName })
        let cities = Set(dates.map { $0.city })
        if venues.count == 1, let venue = venues.first, let city = cities.first {
            return "\(venue) · \(city)"
        }
        return "\(venues.count) teatri · \(cities.count) città"
    }
}

struct AtlasGuide: Codable {
    let reviewedOn: String
    let events: [AtlasGuideEvent]
    let entities: [AtlasPublicEntity]
    let festivals: [AtlasFestival]
    let festivalImages: [String: AtlasArtwork]
    let entityImages: [String: AtlasArtwork]
    var workEditorial: [AtlasWorkEditorial]? = nil
    var composerProfiles: [String: AtlasComposerProfile]? = nil
    var venueProfiles: [AtlasVenueProfile]? = nil

    var workEditorialByID: [String: AtlasWorkEditorial] {
        Dictionary((workEditorial ?? []).map { ($0.work_id, $0) }, uniquingKeysWith: { first, _ in first })
    }
    var venueProfilesByID: [String: AtlasVenueProfile] {
        Dictionary((venueProfiles ?? []).compactMap { profile in
            guard let venueID = profile.canonical_venue_id else { return nil }
            return (venueID, profile)
        }, uniquingKeysWith: { first, _ in first })
    }

    func upcoming(in days: Int, city: String, matching query: String) -> [AtlasGuideEvent] {
        let start = AtlasDates.today
        let end = AtlasDates.daysFromToday(days)
        return events.compactMap { event in
            let dates = event.dates.filter {
                $0.localDate >= start && $0.localDate <= end &&
                (city == "Tutta Italia" || $0.city == city)
            }
            guard !dates.isEmpty else { return nil }
            let filtered = AtlasGuideEvent(id: event.id, title: event.title,
                composer: event.composer, category: event.category,
                workIDs: event.workIDs, stagingIDs: event.stagingIDs, dates: dates,
                detailURL: event.detailURL, artwork: event.artwork)
            let fields = [event.title, event.composer ?? "", event.location]
            return query.isEmpty || fields.contains(where: {
                $0.localizedCaseInsensitiveContains(query)
            }) ? filtered : nil
        }.sorted { ($0.nextDate, $0.title) < ($1.nextDate, $1.title) }
    }
}

enum AtlasGuideAssembler {
    static func assemble(
        catalog: AtlasCatalog,
        programs: [AtlasProgram],
        groups: [AtlasProductionGroup],
        festivals: [AtlasFestival],
        entities: [AtlasPublicEntity],
        posters: [String: AtlasPoster],
        localized: AtlasLocalizedFeed?,
        workEditorial: [AtlasWorkEditorial] = [],
        composerProfiles: [String: AtlasComposerProfile] = [:],
        venueProfiles: [AtlasVenueProfile] = [],
        composerPortraits: [String: AtlasComposerPortrait] = [:]
    ) -> AtlasGuide {
        let works = Dictionary(uniqueKeysWithValues: catalog.works.map { ($0.id, $0) })
        let venues = Dictionary(uniqueKeysWithValues: catalog.venues.map { ($0.id, $0) })
        let stagings = Dictionary(uniqueKeysWithValues: catalog.stagings.map { ($0.id, $0) })
        let byStaging = Dictionary(grouping: catalog.performances.filter { !$0.isCancelled }, by: \.staging_id)
        let entityIndex = Dictionary(uniqueKeysWithValues: entities.map { ($0.type + ":" + $0.id, $0) })

        func posterForWork(_ id: String) -> AtlasArtwork? {
            if let local = localized?.works?[id],
               let art = AtlasArtwork(url: local.path, alt: local.alt,
                   credit: local.credit, license: local.license, sourceURL: local.source_url) {
                return art
            }
            if let poster = posters[id] {
                return AtlasArtwork(url: poster.image_url, alt: poster.alt,
                    credit: poster.credit, license: poster.license, sourceURL: poster.source_url)
            }
            return nil
        }

        func entityArt(_ type: String, _ id: String) -> AtlasArtwork? {
            if type == "composer", let portrait = composerPortraits[id],
               let art = AtlasArtwork(url: portrait.path ?? portrait.url, alt: portrait.alt,
                   credit: portrait.credit, license: portrait.license, sourceURL: portrait.source_url) {
                return art
            }
            guard let entity = entityIndex[type + ":" + id] else { return nil }
            // This is a companion view of Atlas: use the image Atlas publishes and
            // keep its supplied credit, license text, and source link with it.
            for image in [entity.image, entity.fallback_image, entity.editorial_image].compactMap({ $0 }) {
                if let art = AtlasArtwork(url: image.url, alt: image.alt, credit: image.credit,
                    license: image.license, sourceURL: image.source_url) { return art }
            }
            return nil
        }

        func image(_ type: String, _ id: String, _ workIDs: [String]) -> AtlasArtwork? {
            if let art = entityArt(type, id) { return art }
            // A composite program must not inherit one component's poster as if
            // it represented the entire production.
            if workIDs.count == 1, let work = workIDs.first {
                return posterForWork(work) ?? entityArt("opera", work)
            }
            return nil
        }

        var excludedLegacyIDs = Set<String>()
        var excludedStagingDates = Set<String>()
        var events: [AtlasGuideEvent] = []
        let today = AtlasDates.today

        // Programmes are the presentation identity for their complete bill,
        // not multiple independent performances of component works.
        for program in programs {
            // Resolve the exact venue only; no city-wide guess if multiple theatres match.
            let venueCandidates = catalog.venues.filter {
                $0.city == program.municipality &&
                ($0.name == program.venue || $0.display_name == program.venue)
            }
            let programVenueID = venueCandidates.count == 1 ? venueCandidates[0].id : nil
            let ids = Array(Set(program.components.compactMap(\.work_id))).sorted()
            let dates = program.performances.filter { AtlasDates.isValid($0.local_date) }
                .map { p -> AtlasGuideDate in
                    for legacy in p.legacy_performance_ids ?? [] { excludedLegacyIDs.insert(legacy) }
                    for c in program.components {
                        if let stage = c.legacy_staging_id {
                            excludedStagingDates.insert(stage + "|" + p.local_date)
                        }
                    }
                    return AtlasGuideDate(id: p.id, localDate: p.local_date,
                        startsAt: p.starts_at, venueName: program.venue,
                        city: program.municipality, venueID: programVenueID,
                        sourceURL: program.source_url, ticketURL: p.ticket_url)
                }
                .filter { $0.localDate >= today }
                .sorted { ($0.localDate, $0.startsAt ?? "") < ($1.localDate, $1.startsAt ?? "") }
            guard !dates.isEmpty else { continue }
            let composers = Array(Set(program.components.compactMap(\.composer))).sorted()
            let officialArtwork = program.artwork.flatMap { art -> AtlasArtwork? in
                guard art.kind == "official_program_image", art.credit != nil,
                      art.source_url != nil else { return nil }
                return AtlasArtwork(url: art.image_url, alt: art.alt, credit: art.credit,
                    license: art.license, sourceURL: art.source_url)
            }
            events.append(AtlasGuideEvent(id: program.id, title: program.title,
                composer: composers.joined(separator: " / "),
                category: "program", workIDs: ids,
                stagingIDs: program.components.compactMap(\.legacy_staging_id), dates: dates,
                detailURL: entityIndex["production:" + program.id]?.url,
                artwork: officialArtwork ?? image("production", program.id, ids) ?? ids.compactMap(posterForWork).first.map { first in
                    AtlasArtwork(url: first.url, alt: "Immagine di una delle opere del programma: " + first.alt,
                        credit: first.credit, license: first.license, sourceURL: first.sourceURL)!
                }))
        }

        func datesForStage(_ id: String) -> [AtlasGuideDate] {
            guard let stage = stagings[id], let venue = venues[stage.venue_id] else { return [] }
            return (byStaging[id] ?? []).filter {
                !excludedLegacyIDs.contains($0.id) &&
                !excludedStagingDates.contains(id + "|" + $0.local_date) &&
                $0.local_date >= today
            }.map { p in
                AtlasGuideDate(id: p.id, localDate: p.local_date,
                    startsAt: p.time_known == true ? p.starts_at : nil,
                    venueName: venue.display_name ?? venue.name,
                    city: venue.city, venueID: venue.id, sourceURL: p.source_url,
                    ticketURL: p.ticket_url)
            }
        }

        let groupedStageIDs = Set(groups.flatMap(\.staging_ids))
        for group in groups {
            let dates = group.staging_ids.flatMap(datesForStage)
                .sorted { ($0.localDate, $0.startsAt ?? "") < ($1.localDate, $1.startsAt ?? "") }
            guard !dates.isEmpty else { continue }
            let work = works[group.work_id]
            events.append(AtlasGuideEvent(id: group.id, title: group.name,
                composer: work?.composer, category: "group", workIDs: [group.work_id], stagingIDs: group.staging_ids,
                dates: dates, detailURL: entityIndex["production:" + group.id]?.url,
                artwork: image("production", group.id, [group.work_id])))
        }

        for stage in catalog.stagings where !groupedStageIDs.contains(stage.id) {
            let dates = datesForStage(stage.id)
                .sorted { ($0.localDate, $0.startsAt ?? "") < ($1.localDate, $1.startsAt ?? "") }
            guard let work = works[stage.work_id], !dates.isEmpty else { continue }
            let fallbackURL = stage.url.flatMap { path -> String? in
                guard path.hasPrefix("/"), !path.hasPrefix("//") else { return nil }
                return "https://opera.plus/atlas" + path
            }
            events.append(AtlasGuideEvent(id: stage.id, title: work.title,
                composer: work.composer, category: "staging", workIDs: [work.id], stagingIDs: [stage.id],
                dates: dates, detailURL: entityIndex["production:" + stage.id]?.url ?? fallbackURL,
                artwork: image("production", stage.id, [work.id])))
        }
        events.sort { ($0.nextDate, $0.title) < ($1.nextDate, $1.title) }

        var artForEntities: [String: AtlasArtwork] = [:]
        for entity in entities {
            let art = entity.type == "opera"
                ? posterForWork(entity.id) ?? entityArt("opera", entity.id)
                : entityArt(entity.type, entity.id)
            if let art { artForEntities[entity.type + ":" + entity.id] = art }
        }
        for profile in venueProfiles {
            guard let venueID = profile.canonical_venue_id else { continue }
            var art: AtlasArtwork?
            if let file = profile.photo_file, let record = localized?.commons?[file] {
                art = AtlasArtwork(url: record.path, alt: record.alt ?? profile.photo_alt,
                    credit: record.credit ?? profile.photo_credit,
                    license: record.license ?? profile.photo_license,
                    sourceURL: record.source_url ?? profile.photo_source_url)
            }
            if art == nil, let file = profile.photo_file,
               let source = profile.photo_source_url, source.contains("commons.wikimedia.org/wiki/File:") {
                let fileName = file.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? file
                art = AtlasArtwork(
                    url: "https://commons.wikimedia.org/wiki/Special:Redirect/file/" + fileName + "?width=960",
                    alt: profile.photo_alt ?? "Teatro " + profile.name,
                    credit: profile.photo_credit ?? "Wikimedia Commons",
                    license: profile.photo_license, sourceURL: source)
            }
            if art == nil, let imageURL = profile.photo_url {
                art = AtlasArtwork(url: imageURL,
                    alt: profile.photo_alt ?? "Teatro " + profile.name,
                    credit: profile.photo_credit,
                    license: profile.photo_license,
                    sourceURL: profile.photo_source_url ?? imageURL)
            }
            if let art { artForEntities["theatre:" + venueID] = art }
        }
        var festivalImages: [String: AtlasArtwork] = [:]
        for festival in festivals {
            var art: AtlasArtwork?
            if let file = festival.photo_file {
                if let record = localized?.commons?[file] {
                    art = AtlasArtwork(url: record.path, alt: record.alt ?? festival.photo_alt,
                        credit: record.credit ?? festival.photo_credit,
                        license: record.license, sourceURL: record.source_url ?? festival.photo_source_url)
                }
                if art == nil {
                    let fileName = file.replacingOccurrences(of: " ", with: "_")
                        .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? file
                    art = AtlasArtwork(url: "https://commons.wikimedia.org/wiki/Special:Redirect/file/" + fileName + "?width=720",
                        alt: festival.photo_alt, credit: festival.photo_credit,
                        license: nil, sourceURL: festival.photo_source_url)
                }
            }
            if let art { festivalImages[festival.id] = art }
        }

        return AtlasGuide(reviewedOn: catalog.reviewedOn, events: events,
            entities: entities, festivals: festivals, festivalImages: festivalImages,
            entityImages: artForEntities, workEditorial: workEditorial,
            composerProfiles: composerProfiles, venueProfiles: venueProfiles)
    }
}
