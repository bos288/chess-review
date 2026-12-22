# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

The Flutter SDK is at `C:\Users\bobby\dev\flutter`, and the Android SDK at `%LOCALAPPDATA%\Android\Sdk`. Gradle uses Android Studio's JBR (`JAVA_HOME`). The system Java 8 is too old. In Git Bash, don't re-export `JAVA_HOME` as `/c/Program Files/...`: Gradle can't read that form and the build fails. The Windows value already set works. In Bash, if `flutter` isn't on PATH, prefix with `export PATH="/c/Users/bobby/dev/flutter/bin:$PATH"`.

- `flutter pub get` installs dependencies. `dart run tool/fetch_nnue.dart` downloads the ~98 MB Stockfish network into `assets/nnue/`. It isn't in git, and the app won't build without it.
- `dart run build_runner build --delete-conflicting-outputs` regenerates drift code (once the database exists).
- `flutter analyze` lints. `flutter test` runs all tests. `flutter test test/engine/uci_parser_test.dart` runs one file. `flutter test --plain-name "stop cancels"` runs tests by name.
- `flutter emulators --launch pixel_api35` (an x86_64 AVD), then `flutter run`. `flutter build apk --release` builds an arm64-only release.
- **The engine is unusably slow on the emulator. Don't treat that as a bug.** Debug builds compile Stockfish without optimisation (the plugin's CMake switches on the build type), and the plugin's x86_64 build has no SIMD, so even optimised it manages only about 12k nodes/s. To exercise analysis end to end on the emulator, use `flutter build apk --profile --dart-define=FAST_ENGINE=true` (or `flutter run --profile --dart-define=FAST_ENGINE=true`). That gives optimised Stockfish plus 20k-node budgets. Real speed can only be measured on an arm64 phone.
- **Calibration:** each reference game is `test/reference/gameNN.json` (chess.com's labels and accuracies). Save a chess.com review page by hand ("Webpage, Complete") into `calibrgames/`, which git ignores, then run `dart run tool/import_reviews.dart`. It takes the labels from the page's eval graph (`highcharts-point … analysis-<label>-bg`, one per ply), and the moves, ratings and chess.com's accuracies from the public monthly archive (one request per game). It writes no usernames and remembers imported ids in `calibrgames/imported.json`. Record our engine output with the official desktop Stockfish 19 (`C:\Users\bobby\dev\stockfish\stockfish\stockfish-windows-x86-64-universal.exe`, same network as the app) by running `STOCKFISH=<that path> flutter test test/calibration/record_engine_output_test.dart` (add `RECORD_ALL=1` to redo; the recorder runs pass 2 on every best-move position so the pass-2 window can be tuned, and `SECOND_PASS_ONLY=1` adds missing pass-2 results without redoing pass 1). Then `flutter test test/calibration/reference_comparison_test.dart` writes `build/calibration/report.md` (per-game differences, recall/precision, confusion matrix), `sweep.md` (the candidate `ReviewTuning`s in that test side by side) and `moves.csv` (one row per move, for fitting outside the app). Every tuned value is a field of `ReviewTuning` in `thresholds.dart`, whose defaults are the app's.
- Widget tests: drift `watch()` streams never settle under the test's fake clock. Override stream providers in widget tests, and close the database in `tester.runAsync` after pumping an empty widget.
- `SCREENSHOTS=1 flutter test test/ui/screenshots_test.dart` renders every screen in both themes with sample data to `build/screenshots/*.png`. Look at them after any UI change. Text drawn as boxes means a style isn't using the app font.
- Material comes from `package:material_ui/material_ui.dart`. `package:flutter/material.dart` is deprecated in this Flutter version.

## Plan

The milestone plan (M0–M10) is in `C:\Users\bobby\.claude\plans\snoopy-swimming-tiger-of-b847aa9e-6baf-483a-91da-8e8e19c0397f.md`. The design decisions below come from the design interview of 2026-12-18.

## What this app is

A Flutter app for Android and iOS that analyses **finished** chess.com games **on the device** with Stockfish, and presents the analysis as a review similar to chess.com's Game Review. The user enters a chess.com username, picks a game, and gets an evaluation, a label and an eval bar for each move, plus a summary.

## Settled decisions

### Licence and distribution
- **GPLv3, public repository**, because Stockfish is GPL. Every dependency and asset must be GPL-compatible. This is required to publish on the Play Store and the App Store.
- Never copy chess.com's name, logo, icons, colour scheme, board or piece artwork. Apple guideline 4.1 ("Copycats") and Google Play's impersonation policy would get the app rejected. **The layout follows chess.com's Game Review** (eval bar beside the board, eval graph, labelled move list, summary). Colours, label icons, the app name and the board all have to be our own. Use an open-licensed piece set (for example cburnett). The look is our own: a light and a dark theme (`AppColors.light`/`.dark`, read as `context.colors`; Settings has System, Light and Dark) of cool slate surfaces with an orange accent (used sparingly; orange text uses `accentText`, label colours as text go through `legibleOn`), a slate board (`slateBoard`) with cburnett pieces, and drawn label badges. The typeface is Archivo (bundled, OFL), slightly wide for names, headings and figures (`displayStyle`). Chess content carries the richness, not decoration: game rows show the final position on a small board, results are written as tournament scores (1, 0, ½), the profile has a rating curve, and the summary opens with a White/Black slab. Every colour, duration and the one easing curve live in `lib/ui/theme/app_theme.dart`. Never use a green board or chess.com's colours.

### Engine
- Stockfish runs **only on the device**. There is no server, no cloud engine and no online explorer. The only network calls go to the chess.com public API.
- The engine is **Stockfish 19 via `multistockfish`** (`lib/engine/uci_engine.dart` is the only code that talks to it). SF19 uses a **single NNUE network** (`nn-1a298aa575a0.nnue`, ~98 MB), bundled as an asset and copied to the support directory on first launch (`nnue_installer.dart`). The app is therefore about 115–120 MB, which was accepted. Only one engine per flavor can be live at a time.
- Use a **fixed node budget for each position**, not a time limit. That makes results deterministic and cacheable, and slow phones give the same quality, just more slowly. Default to the "standard" level: about chess.com quality, roughly depth 18, about 1 minute per game on a mid-range Android phone. The user picks the level in Settings (`EngineDepth`: Fast 300k, Standard 1M, Deep 3M nodes per position; both passes use the same budget). A finished analysis at another level is kept, with an offer to re-analyse; an unfinished one is finished at the level it started with. Settings shows the time per move on the phone, from the speed measured in the last analysis (stored per thread count) or a short test if there is none.
- Threads = 2 by default (up to 4 on phones with 8 or more cores). Hash = 64 MB. Run the engine off the UI thread.
- dartchess writes castling as king-takes-rook (`e1h1`), but Stockfish writes `e1g1`. Compare game moves with engine moves only in the form `GamePositions.engineUci` produces.
- **Two passes.** Pass 1 runs single-PV on every position. Pass 2 re-runs with `MultiPV 2` only on positions where the player found the best move and the position was undecided (the mover's win probability between 5% and 95% on Lichess's curve; calibration showed chess.com calls many moves in clearly better positions great). Pass 2 is needed to detect *great* and *brilliant*.
- Stream results to the UI as each position completes. Pause analysis when the app goes to the background and resume it from the last completed position. Keep the screen awake while analysing.
- Supported devices: Android arm64 only, minimum Android 8 (API 26); iOS 15 or later. Release builds are filtered to arm64 in `android/app/build.gradle.kts`. Debug builds keep x86_64 (an unoptimised engine build), so the emulator works but its speed means nothing.
- The application ID `com.example.chess_review` is a placeholder. Change it before the first store upload.

### Move classification
- Classify moves by the **drop in win probability** ("expected points"), not centipawn loss. Use chess.com's published approximate thresholds: best 0, excellent ≤0.02, good 0.02–0.05, inaccuracy 0.05–0.10, mistake 0.10–0.20, blunder ≥0.20, except that the blunder line is 0.28 (decided 2026-12-21: the user wants blunder, great and brilliant almost never wrong; 0.28 makes our blunders right 92% of the time on the reference games, against 83%, for a third fewer found). For labels, the win-probability curve steepens with the mover's rating (calibrated on the reference games: chess.com is stricter between strong players). Accuracy and the eval graph keep Lichess's fixed curve.
- Use the full chess.com label set: brilliant, great, best, excellent, good, book, inaccuracy, mistake, missed win, blunder.
- **A blunder must also lose material or allow a forced mate.** This is chess.com's published rule.
- **Great:** the played move is best, and the second-best move (from pass 2) loses at least 0.20 win probability (precision over recall, same decision: right 65% of the time against 56% at 0.10). Moves out of check can be great.
- **Brilliant:** the played move is best or excellent, it leaves material that the opponent can profitably capture (checked with exchange analysis on the affected squares), the player's win probability before the move was below about 0.90, and after the move it's at least about 0.50.
- Base the classifier on **WintrChess's** GPL-3.0 classification logic (github.com/WintrCat/wintrchess). Confirm its licence and attribute it. Keep all thresholds as named constants.
- The rules as built, and where they differ from WintrChess, are listed at the top of `lib/analysis/classifier.dart`. Every number is in `lib/analysis/thresholds.dart`. **Miss** is our own rule, since WintrChess has none: the opponent's last move lost at least 0.10, and the reply gives at least 0.10 back without ending worse than before the opponent's mistake.
- **Book:** use the bundled **lichess-org/chess-openings** dataset (CC0), converted at build time into a position set. Look moves up by the resulting position so transpositions are handled. The same data supplies the opening names.
- **Summary:** each player's accuracy, using **Lichess's published accuracy formula**, except the blend of its two means is 0.9 volatility-weighted and 0.1 harmonic, not half and half (calibrated: Lichess's blend reads about 4 points below chess.com), plus label counts. **No estimated game rating**, since there's no credible model for it. Revisit only with measured data.

### chess.com data
- Published-Data API: `/pub/player/{username}/games/archives` and `/pub/player/{username}/games/{YYYY}/{MM}`. The username must be lowercase. Send a descriptive `User-Agent` and fetch archives one at a time. Players' pictures and titles come from `/pub/player/{username}` (own queue, cached in the `Profiles` table for a week; the pictures themselves load from the URL it gives, on chess.com's image host). There is **no endpoint for fetching a single game by ID**, and unofficial endpoints must not be used.
- **Profiles:** the welcome screen appears only on first launch and asks for the user's own username (checked against chess.com); after that the app opens on their profile (picture, title, country flag, ratings, then recent games: the current month, plus the previous month if the current one has few games). The search button opens any other player's profile. The public API has no name search, so suggestions are players looked at before and the user's opponents, plus an exact lookup of the typed name.
- **Finding older games:** a month picker with an opponent filter, and "paste game link", which scans monthly archives backwards with progress and a cancel button.
- Standard chess only (`rules == "chess"`). Exclude chess960 and other variants. Include all time classes, with a filter.
- Past-month archives never change and are cached. The current month is always re-fetched.

### Persistence
- SQLite via `drift`. **Store the raw engine output** for each position (score or mate, best move, main line, and for pass-2 positions the second-best move and its score), together with the engine version, network file and node budget. **Labels, accuracy and counts are computed when a game is opened, not stored**, so changing a threshold needs no re-analysis.
- If the engine, network or node budget changes, mark old analyses as stale and offer re-analysis. Never force it.
- Save partial analyses position by position, so analysis resumes after a pause or crash.
- **Storage limit:** 200 MB by default, configurable. Remove least-recently-used items first, cached archives before analyses. Starred games and in-progress analyses are never removed. A game's record is stored with its analysis.

### Review screen (first version)
- Board (flippable, from the searched user's side), eval bar (shows "M3"-style mate scores), an eval graph you can tap with label-coloured markers, a move list with label icons, the current move's label and its evaluation before and after, a best-move arrow when the played move wasn't best, the engine's main line, "next mistake" and "next blunder" buttons, and the summary.
- **Left for later:** free exploration with a live engine (the first feature after launch), "retry mistake", and coach-style text explanations.

### Calibration and testing
- Keep a small reference set (5–10 of the user's games, with chess.com's Game Review labels and accuracies entered by hand) in the repo, plus an automated test that compares our output with it. **Never scrape chess.com.**
- Matching chess.com's *brilliant* exactly isn't realistic (even the best free tools catch only about half). Prioritise how close blunder, mistake, inaccuracy and accuracy results are.
- **The ceiling (measured 2026-12-21):** exact agreement is about 63%. Re-fitting every threshold (`FIT=1 flutter test test/calibration/fit_tuning_test.dart`, with two-fold cross-validation) gained nothing out of sample, and the same Stockfish at 8× the nodes (`test/calibration/record_deep_output_test.dart`) changes 15% of its own labels and agreed with chess.com no better. Differences are engine noise, not rules: improve by fixing concrete misjudged moves, not by retuning.

## Development environment
- The developer works on **Windows** and is new to Flutter. Day-to-day work happens in the Android emulator.
- Performance baseline: **a mid-range Android phone.** Tune the node budget and threads so a game takes about 1 minute *on that phone*, not on a flagship.
- iOS: **there's no paid Apple Developer account yet** (it's put off until about a month before the iOS release). Until then, GitHub Actions macOS runners do an **unsigned** iOS build (`flutter build ios --no-codesign`) so the iOS version keeps compiling. Real-device checks: the CI iOS job (run only by hand: `gh workflow run ci.yml`, then `gh run list --workflow ci.yml`) uploads an unsigned release `.ipa` (artifact `chess-review-beta-ipa`; `gh run download <run> -n chess-review-beta-ipa`), which the developer installs on their iPhone 15 from Windows with Sideloadly and a free Apple ID. Sideloadly needs the apple.com iTunes (not the Microsoft Store one) for the Apple Mobile Device driver. Free-account installs expire after 7 days. TestFlight and CI uploads come once the account exists.
