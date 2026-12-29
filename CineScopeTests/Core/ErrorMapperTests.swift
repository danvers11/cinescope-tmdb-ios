import XCTest
@testable import CineScope

final class ErrorMapperTests: XCTestCase {

    func testMapsMissingApiKeyDirectly() {
        XCTAssertEqual(ErrorMapper.map(AppError.missingApiKey), .missingApiKey)
    }

    func testMapsOfflineURLErrorToNoInternet() {
        XCTAssertEqual(ErrorMapper.map(URLError(.notConnectedToInternet)), .noInternet)
        XCTAssertEqual(ErrorMapper.map(URLError(.cannotFindHost)), .noInternet)
    }

    func testMapsTimeoutURLErrorToTimeout() {
        XCTAssertEqual(ErrorMapper.map(URLError(.timedOut)), .timeout)
    }

    func testMapsHTTPStatusCodes() {
        XCTAssertEqual(ErrorMapper.mapHTTPStatus(401), .unauthorized)
        XCTAssertEqual(ErrorMapper.mapHTTPStatus(403), .unauthorized)
        XCTAssertEqual(ErrorMapper.mapHTTPStatus(404), .notFound)
        XCTAssertEqual(ErrorMapper.mapHTTPStatus(503), .serverError(503))
    }

    func testMapsUnexpectedHTTPStatusToUnknown() {
        if case .unknown = ErrorMapper.mapHTTPStatus(429) {
            return
        }
        XCTFail("Expected .unknown for HTTP 429")
    }
}
