import XCTest
@testable import AtlasIPhone

final class AtlasGuideTests: XCTestCase {
    private func sampleCatalog() -> AtlasCatalog {
        AtlasCatalog(
            reviewedOn: "2026-12-18",
            works: [
                AtlasWork(id: "oa-w-1", title: "Cavalleria rusticana", composer: "Pietro Mascagni", route_slug: "cavalleria-rusticana"),
                AtlasWork(id: "oa-w-2", title: "Pagliacci", composer: "Ruggero Leoncavallo", route_slug: "pagliacci")
            ],
            venues: [
                AtlasVenue(id: "oa-v-1", name: "Teatro Regio", display_name: nil, city: "Torino", region: "Piemonte"),
                AtlasVenue(id: "oa-v-2", name: "Teatro Sociale", display_name: nil, city: "Como", region: "Lombardia")
            ],
            stagings: [
                AtlasStaging(id: "oa-s-1", work_id: "oa-w-1", venue_id: "oa-v-1", url: "/torino/regio/cavalleria/", source_url: "https://example.org/cavalleria", season: nil),
                AtlasStaging(id: "oa-s-2", work_id: "oa-w-2", venue_id: "oa-v-1", url: "/torino/regio/pagliacci/", source_url: "https://example.org/pagliacci", season: nil),
                AtlasStaging(id: "oa-s-3", work_id: "oa-w-1", venue_id: "oa-v-2", url: "/como/sociale/cavalleria/", source_url: "https://example.org/cavalleria", season: nil)
            ],
            performances: [
                AtlasPerformance(id: "oa-r-1", staging_id: "oa-s-1", local_date: "2099-01-05", starts_at: "2099-01-05T20:00:00+01:00", time_known: true, status: "announced", source_url: nil),
                AtlasPerformance(id: "oa-r-2", staging_id: "oa-s-2", local_date: "2099-01-05", starts_at: "2099-01-05T20:00:00+01:00", time_known: true, status: "announced", source_url: nil),
                AtlasPerformance(id: "oa-r-3", staging_id: "oa-s-3", local_date: "2099-01-06", starts_at: "2099-01-06T19:00:00+01:00", time_known: true, status: "announced", source_url: nil)
            ]
        )
    }

    func testCompositeProgramDoesNotDuplicateComponentRecitals() {
        let program = AtlasProgram(id: "oa-p-01", title: "Cavalleria rusticana / Pagliacci",
            components: [
                AtlasProgramComponent(title: "Cavalleria rusticana", composer: "Pietro Mascagni", work_id: "oa-w-1", legacy_staging_id: "oa-s-1"),
                AtlasProgramComponent(title: "Pagliacci", composer: "Ruggero Leoncavallo", work_id: "oa-w-2", legacy_staging_id: "oa-s-2")
            ],
            venue: "Teatro Regio", municipality: "Torino", source_url: "https://example.org/program",
            performances: [AtlasProgramDate(id: "oa-pr-01", local_date: "2099-01-05",
                starts_at: "2099-01-05T20:00:00+01:00", legacy_performance_ids: ["oa-r-1", "oa-r-2"])])
        let guide = AtlasGuideAssembler.assemble(catalog: sampleCatalog(),
            programs: [program], groups: [], festivals: [], entities: [], posters: [:], localized: nil)
        XCTAssertEqual(guide.events.count, 2)
        XCTAssertEqual(guide.events.filter { $0.id == "oa-p-01" }.count, 1)
        XCTAssertFalse(guide.events.contains { $0.id == "oa-s-1" || $0.id == "oa-s-2" })
        XCTAssertEqual(guide.events.first { $0.id == "oa-p-01" }?.workIDs, ["oa-w-1", "oa-w-2"])
    }

    func testProductionGroupPreservesMultipleVenueDates() {
        let group = AtlasProductionGroup(id: "oa-g-01", work_id: "oa-w-1",
            name: "Cavalleria — tour", staging_ids: ["oa-s-1", "oa-s-3"],
            official_source: "https://example.org/")
        let guide = AtlasGuideAssembler.assemble(catalog: sampleCatalog(),
            programs: [], groups: [group], festivals: [], entities: [], posters: [:], localized: nil)
        XCTAssertEqual(guide.events.filter { $0.id == "oa-g-01" }.count, 1)
        let grouped = guide.events.first { $0.id == "oa-g-01" }!
        XCTAssertEqual(grouped.dates.count, 2)
        XCTAssertEqual(Set(grouped.dates.map(\.city)), Set(["Torino", "Como"]))
        XCTAssertFalse(guide.events.contains { $0.id == "oa-s-1" || $0.id == "oa-s-3" })
    }

    func testLocalAtlasArtworkIsUsedWhenAvailable() {
        let local = AtlasLocalizedFeed(schema_version: 1,
            works: ["oa-w-1": AtlasLocalizedImage(
                path: "/atlas/assets/images/media/abc.webp", alt: "Opera originale",
                credit: "Archivio Atlas", source_url: "https://example.org/image",
                license: "CC BY", license_url: nil)],
            commons: nil)
        let guide = AtlasGuideAssembler.assemble(catalog: sampleCatalog(),
            programs: [], groups: [], festivals: [], entities: [], posters: [:], localized: local)
        let image = guide.events.first { $0.id == "oa-s-1" }?.artwork
        XCTAssertEqual(image?.url, "https://opera.plus/atlas/assets/images/media/abc.webp")
        XCTAssertEqual(image?.credit, "Archivio Atlas")
    }

    func testUntrustedImageURLIsRejected() {
        XCTAssertNil(AtlasArtwork(url: "javascript:alert(1)", alt: nil, credit: nil, license: nil, sourceURL: nil))
        XCTAssertNil(AtlasArtwork(url: "http://example.org/image", alt: nil, credit: nil, license: nil, sourceURL: nil))
    }
    func testMissingHistoricalReferencesDoNotDuplicateOrBreakTheCatalog() {
        let catalog = sampleCatalog()
        let retiredGroup = AtlasProductionGroup(
            id: "oa-g-old", work_id: "oa-w-1", name: "Tour storico",
            staging_ids: ["oa-s-missing"], official_source: nil)
        let program = AtlasProgram(
            id: "oa-p-current", title: "Dittico",
            components: [
                AtlasProgramComponent(title: "Cavalleria rusticana", composer: "Pietro Mascagni",
                    work_id: "oa-w-1", legacy_staging_id: "oa-s-missing")
            ],
            venue: "Teatro Regio", municipality: "Torino", source_url: "https://example.org/program",
            performances: [AtlasProgramDate(id: "oa-pr-current", local_date: "2099-01-05",
                starts_at: nil, legacy_performance_ids: ["oa-r-missing"])]
        )
        let guide = AtlasGuideAssembler.assemble(catalog: catalog,
            programs: [program], groups: [retiredGroup], festivals: [],
            entities: [], posters: [:], localized: nil)
        XCTAssertTrue(guide.events.contains { $0.id == "oa-p-current" })
        XCTAssertFalse(guide.events.contains { $0.id == "oa-g-old" })
        XCTAssertEqual(guide.events.filter { $0.id == "oa-p-current" }.count, 1)
    }

    func testCompositeProgramLinksToExactCanonicalVenue() {
        let program = AtlasProgram(
            id: "oa-p-with-venue",
            title: "Dittico",
            components: [
                AtlasProgramComponent(title: "Cavalleria rusticana", composer: "Pietro Mascagni",
                    work_id: "oa-w-1", legacy_staging_id: nil)
            ],
            venue: "Teatro Regio", municipality: "Torino",
            source_url: "https://example.org/program",
            performances: [AtlasProgramDate(id: "oa-pr-venue", local_date: "2099-01-05",
                starts_at: "2099-01-05T20:00:00+01:00", legacy_performance_ids: nil)])
        let guide = AtlasGuideAssembler.assemble(catalog: sampleCatalog(),
            programs: [program], groups: [], festivals: [], entities: [],
            posters: [:], localized: nil)
        XCTAssertEqual(guide.events.first { $0.id == program.id }?.dates.first?.venueID, "oa-v-1")
    }

    func testProgrammePageIsNotMislabelledAsOfficialTicketing() {
        var recital = AtlasGuideDate(
            id: "oa-pr-test", localDate: "2099-01-05",
            startsAt: "2099-01-05T20:00:00+01:00",
            venueName: "Teatro Regio", city: "Torino", venueID: "oa-v-1",
            sourceURL: "https://www.teatroregio.torino.it/opera")
        XCTAssertNotNil(AtlasOfficialDestination.programmeURL(for: recital))
        XCTAssertNil(AtlasOfficialDestination.ticketURL(for: recital))

        recital.ticketURL = "https://www.teatroregio.torino.it/biglietteria"
        XCTAssertEqual(AtlasOfficialDestination.ticketURL(for: recital)?.host,
                       "www.teatroregio.torino.it")

        recital.ticketURL = "http://example.org/not-https"
        XCTAssertNil(AtlasOfficialDestination.ticketURL(for: recital))
        recital.ticketURL = "https://user:pass@example.org/ticket"
        XCTAssertNil(AtlasOfficialDestination.ticketURL(for: recital))
    }

    func testDecodingExplicitTicketURL() throws {
        let raw = """
        {
          "id": "oa-r-test",
          "staging_id": "oa-s-test",
          "local_date": "2099-01-05",
          "source_url": "https://example.org/program",
          "ticket_url": "https://example.org/tickets"
        }
        """.data(using: .utf8)!
        let performance = try JSONDecoder().decode(AtlasPerformance.self, from: raw)
        XCTAssertEqual(performance.ticket_url, "https://example.org/tickets")
    }

    func testAmbiguousProgramVenueNeverGuessesByCity() {
        let existing = sampleCatalog()
        let duplicate = AtlasVenue(id: "oa-v-duplicate", name: "Teatro Regio",
            display_name: nil, city: "Torino", region: "Piemonte")
        let catalog = AtlasCatalog(reviewedOn: existing.reviewedOn,
            works: existing.works, venues: existing.venues + [duplicate],
            stagings: existing.stagings, performances: existing.performances)
        let program = AtlasProgram(
            id: "oa-p-ambiguous", title: "Dittico",
            components: [AtlasProgramComponent(title: "Cavalleria rusticana",
                composer: "Pietro Mascagni", work_id: "oa-w-1", legacy_staging_id: nil)],
            venue: "Teatro Regio", municipality: "Torino",
            source_url: "https://example.org/program",
            performances: [AtlasProgramDate(id: "oa-pr-ambiguous", local_date: "2099-01-05",
                starts_at: nil, legacy_performance_ids: nil)])
        let guide = AtlasGuideAssembler.assemble(catalog: catalog,
            programs: [program], groups: [], festivals: [], entities: [],
            posters: [:], localized: nil)
        XCTAssertNil(guide.events.first { $0.id == program.id }?.dates.first?.venueID)
    }

}
