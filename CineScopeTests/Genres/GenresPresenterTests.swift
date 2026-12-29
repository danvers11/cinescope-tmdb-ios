import XCTest
@testable import CineScope

@MainActor
final class GenresPresenterTests: XCTestCase {

    private final class FakeGenresInteractor: GenresInteractorInputProtocol {
        var fetchCallCount = 0
        func fetchGenres() {
            fetchCallCount += 1
        }
    }

    private final class FakeGenresRouter: GenresRouterProtocol {
        var navigatedGenre: Genre?
        func navigateToMovies(genre: Genre) {
            navigatedGenre = genre
        }
    }

    func testLoadsAndDisplaysGenres() {
        let interactor = FakeGenresInteractor()
        let router = FakeGenresRouter()
        let presenter = GenresPresenter(interactor: interactor, router: router)

        presenter.viewDidLoad()
        XCTAssertEqual(interactor.fetchCallCount, 1)
        XCTAssertEqual(presenter.state, .loading)

        let genres = [Genre(id: 28, name: "Action"), Genre(id: 18, name: "Drama")]
        presenter.didFetchGenres(genres)
        XCTAssertEqual(presenter.state, .loaded(genres))
    }

    func testHandlesEmptyAndErrorAndRetry() {
        let interactor = FakeGenresInteractor()
        let router = FakeGenresRouter()
        let presenter = GenresPresenter(interactor: interactor, router: router)

        presenter.didFetchGenres([])
        XCTAssertEqual(presenter.state, .empty)

        presenter.didFailToFetchGenres(.noInternet)
        XCTAssertEqual(presenter.state, .error(.noInternet))

        presenter.retry()
        XCTAssertEqual(presenter.state, .loading)
        XCTAssertEqual(interactor.fetchCallCount, 1)
    }

    func testRoutesToSelectedGenre() {
        let interactor = FakeGenresInteractor()
        let router = FakeGenresRouter()
        let presenter = GenresPresenter(interactor: interactor, router: router)

        let genre = Genre(id: 35, name: "Comedy")
        presenter.didSelectGenre(genre)
        XCTAssertEqual(router.navigatedGenre, genre)
    }
}
