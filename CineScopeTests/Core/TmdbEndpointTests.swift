import XCTest
@testable import CineScope

final class TmdbEndpointTests: XCTestCase {

    func testUsesBearerHeaderWhenAccessTokenIsPresent() throws {
        let config = TmdbConfig(
            baseURL: "https://api.themoviedb.org/3",
            imageBaseURL: TmdbImageURL.defaultBaseURL,
            apiKey: "v3-key",
            accessToken: "v4-token"
        )
        let request = try TmdbEndpoint.genres().makeRequest(config: config)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer v4-token")
        XCTAssertFalse(request.url?.absoluteString.contains("api_key=") ?? true)
    }

    func testUsesApiKeyQueryItemWhenOnlyApiKeyIsPresent() throws {
        let config = TmdbConfig(
            baseURL: "https://api.themoviedb.org/3",
            imageBaseURL: TmdbImageURL.defaultBaseURL,
            apiKey: "v3-key",
            accessToken: ""
        )
        let request = try TmdbEndpoint.discoverMovies(genreId: 28, page: 2).makeRequest(config: config)
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertTrue(request.url?.absoluteString.contains("api_key=v3-key") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("with_genres=28") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("page=2") ?? false)
    }

    func testThrowsMissingApiKeyWhenBothCredentialsAreBlank() {
        let config = TmdbConfig(
            baseURL: "https://api.themoviedb.org/3",
            imageBaseURL: TmdbImageURL.defaultBaseURL,
            apiKey: "   ",
            accessToken: ""
        )
        XCTAssertThrowsError(try TmdbEndpoint.genres().makeRequest(config: config)) { error in
            XCTAssertEqual(error as? AppError, .missingApiKey)
        }
    }
}
