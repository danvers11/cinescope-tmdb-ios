# CineScope — TMDB Movies (iOS, VIPER)

A native iOS movie discovery app built with **Swift**, **VIPER Architecture**, **SwiftUI** (hosted inside `UIKit` `UINavigationController` routers), **async/await `URLSession`**, **`WKWebView`**, and **XCTest**, using [The Movie Database (TMDB) API](https://api.themoviedb.org).

The project ships with a ready-to-open **`CineScope.xcodeproj`** so you can open, edit, build, and run it directly in **Xcode 15 / 16+**.

## Implemented User Stories (Option 1)

1. **Movie Genres Screen** — Displays official movie genres from `GET /3/genre/movie/list` (`CineScope/Modules/Genres`).
2. **Discover Movies by Genre** — Paginated 2-column movie poster grid from `GET /3/discover/movie?with_genres={id}&page={page}` with pull-to-refresh (`CineScope/Modules/MoviesByGenre`).
3. **Movie Detail Screen** — Shows backdrop, poster, title, tagline, rating, vote count, release year, runtime, language, status, wrapping genre chips, and overview from `GET /3/movie/{movie_id}` (`CineScope/Modules/MovieDetail`).
4. **User Reviews** — Endless scrolling reviews with author avatar, rating, date, and expand/collapse *Read more / Show less* from `GET /3/movie/{movie_id}/reviews?page={page}`.
5. **YouTube Trailer** — Selects the best YouTube video from `GET /3/movie/{movie_id}/videos` (priority: official Trailer → unofficial Trailer → official Teaser → teaser/other YouTube video), embeds it inline via `WKWebView` (`youtube-nocookie.com`), and includes an **Open in YouTube** fallback button.
6. **Endless Scrolling** — Implemented with page tracking, deduplication, prefetch threshold, loading footer, and error/retry footer for both movies-by-genre and user reviews.
7. **Positive & Negative Cases** — Covers loading, empty, missing API key, unauthorized (401/403), not found (404), server error (5xx), timeout, offline/network errors, decoding errors, missing trailer fallback, plus `XCTest` unit tests for Core and all 3 VIPER Presenters.

## Architecture (VIPER)

Each feature module under `CineScope/Modules/` follows strict **VIPER** separation with `weak` back-references to prevent retain cycles:

- **Contracts** — Protocol interfaces connecting View, Presenter, Interactor, and Router
- **Entity** — Domain structs and `Decodable` DTOs with safe null/blank normalization
- **Interactor** — Async/await API calls via `TmdbServiceProtocol` and `ErrorMapper`
- **Presenter** — `@MainActor` `ObservableObject` managing view state, pagination, and routing commands
- **Router** — Assembles the module (`build(...)`) and navigates via `UINavigationController`
- **View** — SwiftUI dark cinema interface hosted inside `UIHostingController`

No external third-party Swift packages are required to build the project out of the box.

## Open & Run in Xcode

1. Open `CineScope.xcodeproj` in **Xcode 15 / 16+** (iOS 16.0 deployment target).
2. Configure your TMDB credentials (never commit `Config/Secrets.xcconfig`):
   ```bash
   cp Config/Secrets.xcconfig.example Config/Secrets.xcconfig
   ```
3. Edit `Config/Secrets.xcconfig` and fill in **one** of:
   ```xcconfig
   // Option A: TMDB v3 API Key
   TMDB_API_KEY = your_tmdb_api_key_here

   // Option B: TMDB v4 Read Access Token (takes priority if both are set)
   TMDB_ACCESS_TOKEN = your_tmdb_read_access_token_here
   ```
4. Select the **`CineScope`** scheme and an iPhone/iPad Simulator (or device with your Development Team set under *Signing & Capabilities*).
5. Press **Cmd + R** to run, or **Cmd + U** to run `CineScopeTests`.

> `Config/Base.xcconfig` uses an optional `#include? "Secrets.xcconfig"`, so the project compiles cleanly even before you create `Config/Secrets.xcconfig` and shows a friendly **TMDB API Key Required** screen at runtime.

## Project Structure

```text
tmdb-movies-ios/
├── CineScope.xcodeproj/
│   ├── project.pbxproj
│   └── xcshareddata/xcschemes/CineScope.xcscheme
├── Config/
│   ├── Base.xcconfig
│   └── Secrets.xcconfig.example
├── CineScope/
│   ├── App/                   # AppDelegate, SceneDelegate, Info.plist
│   ├── Core/
│   │   ├── Common/            # AppError, ErrorMapper, TmdbImageURL, TrailerSelector
│   │   ├── Network/           # TmdbConfig, TmdbEndpoint, NetworkClient, TmdbService
│   │   └── Theme/             # CineScopeTheme (dark cinema palette)
│   ├── Shared/Components/     # StateViews, RatingBadge, YouTubePlayerView
│   ├── Modules/
│   │   ├── Genres/            # Full VIPER module
│   │   ├── MoviesByGenre/     # Full VIPER module
│   │   └── MovieDetail/       # Full VIPER module
│   └── Resources/Assets.xcassets/
└── CineScopeTests/
    ├── Core/                  # ErrorMapper, TmdbImageURL, TrailerSelector, TmdbEndpoint tests
    ├── Genres/                # GenresPresenterTests
    ├── MoviesByGenre/         # MoviesByGenrePresenterTests
    └── MovieDetail/           # MovieDetailPresenterTests
```
