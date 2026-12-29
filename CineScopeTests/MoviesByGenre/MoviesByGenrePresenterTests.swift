import XCTest
@testable import CineScope

@MainActor
final class MoviesByGenrePresenterTests: XCTestCase {

    private final class FakeMoviesInteractor: MoviesByGenreInteractorInputProtocol {
        var requestedPages: [Int] = []
        func fetchMovies(genreId: Int, page: Int) {
            requestedPages.append(page)
        }
    }

    private final class FakeMoviesRouter: MoviesByGenreRouterProtocol {
        var navigatedMovie: Movie?
        func navigateToDetail(movie: Movie) {
            navigatedMovie = movie
        }
    }

    func testPaginatesAndDeduplicatesMovies() {
        let interactor = FakeMoviesInteractor()
        let router = FakeMoviesRouter()
        let presenter = MoviesByGenrePresenter(
            genre: Genre(id: 28, name: "Action"),
            interactor: interactor,
            router: router
        )

        presenter.viewDidLoad()
        XCTAssertEqual(interactor.requestedPages, [1])

        let m1 = makeMovie(id: 1)
        let m2 = makeMovie(id: 2)
        presenter.didFetchMovies(page: MoviePage(page: 1, totalPages: 3, movies: [m1, m2]))
        XCTAssertEqual(presenter.state, .loaded)
        XCTAssertEqual(presenter.movies.map(\.id), [1, 2])

        presenter.loadNextPageIfNeeded(currentMovie: m2)
        XCTAssertTrue(presenter.isLoadingMore)
        XCTAssertEqual(interactor.requestedPages, [1, 2])

        // Duplicate id 2 should be ignored when appending page 2.
        let m3 = makeMovie(id: 3)
        presenter.didFetchMovies(page: MoviePage(page: 2, totalPages: 3, movies: [m2, m3]))
        XCTAssertFalse(presenter.isLoadingMore)
        XCTAssertEqual(presenter.movies.map(\.id), [1, 2, 3])
    }

    func testHandlesInitialEmptyAndAppendError() {
        let interactor = FakeMoviesInteractor()
        let router = FakeMoviesRouter()
        let presenter = MoviesByGenrePresenter(
            genre: Genre(id: 28, name: "Action"),
            interactor: interactor,
            router: router
        )

        presenter.didFetchMovies(page: MoviePage(page: 1, totalPages: 1, movies: []))
        XCTAssertEqual(presenter.state, .empty)

        let m1 = makeMovie(id: 1)
        presenter.didFetchMovies(page: MoviePage(page: 1, totalPages: 2, movies: [m1]))
        presenter.didFailToFetchMovies(error: .timeout, forPage: 2)

        XCTAssertEqual(presenter.state, .loaded)
        XCTAssertEqual(presenter.appendError, .timeout)

        presenter.retryLoadMore()
        XCTAssertEqual(interactor.requestedPages, [2])
        XCTAssertNil(presenter.appendError)
    }

    func testHandlesInitialError() {
        let presenter = MoviesByGenrePresenter(
            genre: Genre(id: 28, name: "Action"),
            interactor: FakeMoviesInteractor(),
            router: FakeMoviesRouter()
        )
        presenter.didFailToFetchMovies(error: .unauthorized, forPage: 1)
        XCTAssertEqual(presenter.state, .error(.unauthorized))
    }

    private func makeMovie(id: Int) -> Movie {
        Movie(
            id: id,
            title: "Movie \(id)",
            overview: "",
            posterURL: nil,
            backdropURL: nil,
            releaseDate: "2026-01-01",
            voteAverage: 7.5,
            voteCount: 100
        )
    }
}
