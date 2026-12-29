import XCTest
@testable import CineScope

@MainActor
final class MovieDetailPresenterTests: XCTestCase {

    private final class FakeDetailInteractor: MovieDetailInteractorInputProtocol {
        var didCallFetchDetail = false
        var requestedReviewPages: [Int] = []

        func fetchDetailAndTrailer(movieId: Int) {
            didCallFetchDetail = true
        }

        func fetchReviews(movieId: Int, page: Int) {
            requestedReviewPages.append(page)
        }
    }

    private final class FakeDetailRouter: MovieDetailRouterProtocol {
        var didNavigateBack = false
        func navigateBack() {
            didNavigateBack = true
        }
    }

    private let sampleDetail = MovieDetail(
        id: 10,
        title: "Inception",
        tagline: "Dream deeper.",
        overview: "A thief steals secrets through dream-sharing.",
        posterURL: nil,
        backdropURL: nil,
        releaseDate: "2010-07-16",
        runtimeMinutes: 148,
        voteAverage: 8.4,
        voteCount: 35000,
        status: "Released",
        originalLanguage: "EN",
        genres: [Genre(id: 28, name: "Action")]
    )

    private let sampleTrailer = MovieVideo(
        id: "v1",
        name: "Official Trailer",
        key: "YoHD9XEInc0",
        site: "YouTube",
        type: "Trailer",
        official: true
    )

    func testLoadsDetailTrailerAndPaginatesReviews() {
        let interactor = FakeDetailInteractor()
        let presenter = MovieDetailPresenter(
            movieId: 10,
            interactor: interactor,
            router: FakeDetailRouter()
        )

        presenter.viewDidLoad()
        XCTAssertTrue(interactor.didCallFetchDetail)
        XCTAssertEqual(interactor.requestedReviewPages, [1])

        presenter.didFetchDetail(sampleDetail, trailer: sampleTrailer)
        XCTAssertEqual(presenter.detailState, .loaded(detail: sampleDetail, trailer: sampleTrailer))

        let r1 = Review(id: "r1", author: "Alice", username: "alice", avatarURL: nil, rating: 9, content: "Great!", createdAt: "2026-01-01")
        presenter.didFetchReviews(page: ReviewPage(page: 1, totalPages: 2, reviews: [r1]))
        XCTAssertEqual(presenter.reviewsState, .loaded)

        presenter.loadNextReviewsPageIfNeeded(currentReview: r1)
        XCTAssertEqual(interactor.requestedReviewPages, [1, 2])
    }

    func testHandlesDetailErrorAndEmptyReviewsAndAppendError() {
        let interactor = FakeDetailInteractor()
        let presenter = MovieDetailPresenter(
            movieId: 10,
            interactor: interactor,
            router: FakeDetailRouter()
        )

        presenter.didFailToFetchDetail(.notFound)
        XCTAssertEqual(presenter.detailState, .error(.notFound))

        presenter.didFetchReviews(page: ReviewPage(page: 1, totalPages: 1, reviews: []))
        XCTAssertEqual(presenter.reviewsState, .empty)

        let r1 = Review(id: "r1", author: "Bob", username: "bob", avatarURL: nil, rating: nil, content: "Nice.", createdAt: "")
        presenter.didFetchReviews(page: ReviewPage(page: 1, totalPages: 2, reviews: [r1]))
        presenter.didFailToFetchReviews(error: .noInternet, forPage: 2)
        XCTAssertEqual(presenter.reviewsState, .loaded)
        XCTAssertEqual(presenter.reviewsAppendError, .noInternet)
    }
}
