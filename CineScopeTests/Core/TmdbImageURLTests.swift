import XCTest
@testable import CineScope

final class TmdbImageURLTests: XCTestCase {

    private let baseURL = "https://image.tmdb.org/t/p/"

    func testBuildsPosterAndBackdropURLs() {
        XCTAssertEqual(
            TmdbImageURL.poster("/abc.jpg", baseURL: baseURL)?.absoluteString,
            "\(baseURL)w500/abc.jpg"
        )
        XCTAssertEqual(
            TmdbImageURL.poster("abc.jpg", baseURL: baseURL)?.absoluteString,
            "\(baseURL)w500/abc.jpg"
        )
        XCTAssertEqual(
            TmdbImageURL.backdrop("/bg.jpg", baseURL: baseURL)?.absoluteString,
            "\(baseURL)w780/bg.jpg"
        )
    }

    func testReturnsNilForEmptyOrWhitespacePaths() {
        XCTAssertNil(TmdbImageURL.poster(nil, baseURL: baseURL))
        XCTAssertNil(TmdbImageURL.poster("   ", baseURL: baseURL))
        XCTAssertNil(TmdbImageURL.backdrop("", baseURL: baseURL))
        XCTAssertNil(TmdbImageURL.avatar(nil, baseURL: baseURL))
    }

    func testHandlesExternalGravatarAvatarPaths() {
        XCTAssertEqual(
            TmdbImageURL.avatar("/https://secure.gravatar.com/avatar/xyz.jpg", baseURL: baseURL)?.absoluteString,
            "https://secure.gravatar.com/avatar/xyz.jpg"
        )
        XCTAssertEqual(
            TmdbImageURL.avatar("/local.png", baseURL: baseURL)?.absoluteString,
            "\(baseURL)w185/local.png"
        )
    }
}
