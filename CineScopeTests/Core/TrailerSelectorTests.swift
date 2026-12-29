import XCTest
@testable import CineScope

final class TrailerSelectorTests: XCTestCase {

    func testPrefersOfficialYouTubeTrailer() {
        let videos = [
            makeVideo(id: "1", key: "teaser", site: "YouTube", type: "Teaser", official: true),
            makeVideo(id: "2", key: "unofficial", site: "YouTube", type: "Trailer", official: false),
            makeVideo(id: "3", key: "official", site: "YouTube", type: "Trailer", official: true)
        ]
        XCTAssertEqual(TrailerSelector.selectBestTrailer(from: videos)?.key, "official")
    }

    func testFallsBackToOfficialTeaserWhenNoTrailerExists() {
        let videos = [
            makeVideo(id: "1", key: "clip", site: "YouTube", type: "Clip", official: true),
            makeVideo(id: "2", key: "teaser", site: "YouTube", type: "Teaser", official: true)
        ]
        XCTAssertEqual(TrailerSelector.selectBestTrailer(from: videos)?.key, "teaser")
    }

    func testIgnoresNonYouTubeAndBlankKeys() {
        let videos = [
            makeVideo(id: "1", key: "vimeo123", site: "Vimeo", type: "Trailer", official: true),
            makeVideo(id: "2", key: "   ", site: "YouTube", type: "Trailer", official: true)
        ]
        XCTAssertNil(TrailerSelector.selectBestTrailer(from: videos))
    }

    private func makeVideo(id: String, key: String, site: String, type: String, official: Bool) -> MovieVideo {
        MovieVideo(id: id, name: "Video \(id)", key: key, site: site, type: type, official: official)
    }
}
