import XCTest
@testable import AtlasIPhone

final class AtlasModelsTests: XCTestCase {
    func testCancelledEventsAreExcluded() throws {
        let catalog = AtlasCatalog(
            reviewedOn: "2026-12-18",
            works: [AtlasWork(id: "oa-w-1", title: "Test", composer: "Autore", route_slug: "test")],
            venues: [AtlasVenue(id: "oa-v-1", name: "Teatro", display_name: nil, city: "Torino", region: "Piemonte")],
            stagings: [AtlasStaging(id: "oa-s-1", work_id: "oa-w-1", venue_id: "oa-v-1", url: "/torino/teatro/test/", source_url: nil, season: nil)],
            performances: [
                AtlasPerformance(id: "oa-r-1", staging_id: "oa-s-1", local_date: "2027-01-14",
                                 starts_at: "2027-01-14T20:00:00+01:00", time_known: true,
                                 status: "cancelled", source_url: nil),
                AtlasPerformance(id: "oa-r-2", staging_id: "oa-s-1", local_date: "2027-01-15",
                                 starts_at: nil, time_known: false,
                                 status: "announced", source_url: nil)
            ]
        )
        try catalog.validate()
        let shows = catalog.upcomingShows(from: "2027-01-01")
        XCTAssertEqual(shows.count, 1)
        XCTAssertEqual(shows.first?.performances.map(\.id), ["oa-r-2"])
        XCTAssertEqual(shows.first?.performances.first?.timeLabel, "Orario da confermare")
    }

    func testOrphanStagingRejected() {
        let catalog = AtlasCatalog(
            reviewedOn: "2026-12-18",
            works: [AtlasWork(id: "oa-w-1", title: "Test", composer: "Autore", route_slug: nil)],
            venues: [AtlasVenue(id: "oa-v-1", name: "Teatro", display_name: nil, city: "Torino", region: nil)],
            stagings: [AtlasStaging(id: "oa-s-1", work_id: "missing", venue_id: "oa-v-1", url: nil, source_url: nil, season: nil)],
            performances: []
        )
        XCTAssertThrowsError(try catalog.validate())
    }

    func testDatesAreStrict() {
        XCTAssertTrue(AtlasDates.isValid("2027-01-15"))
        XCTAssertFalse(AtlasDates.isValid("2027-1-15"))
        XCTAssertFalse(AtlasDates.isValid("not-a-date"))
    }

    func testKnownSHA256() {
        XCTAssertEqual(AtlasFeedClient.digest(Data("abc".utf8)),
                       "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }
}
