# chess_review (working title)

A Flutter app for Android and iOS that reviews your finished chess.com games
with Stockfish **running on your phone**. There's no server and no cloud
engine: the only network requests go to chess.com's public API, to fetch the
games.

Enter a chess.com username, pick a game, and get an evaluation, an eval bar
and a label (best, mistake, blunder…) for every move, plus each player's
accuracy.

Not affiliated with or endorsed by Chess.com.

## Building

Requirements: the Flutter stable SDK and the Android SDK. iOS builds also
need macOS with Xcode.

```sh
flutter pub get
dart run tool/fetch_nnue.dart   # downloads the ~98 MB Stockfish network (not in git)
flutter run
```

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE).

This app includes:
- [Stockfish](https://stockfishchess.org) (GPL-3.0), via
  [multistockfish](https://github.com/lichess-org/dart-multistockfish)
  (GPL-3.0)
- [dartchess](https://github.com/lichess-org/dartchess) and
  [chessground](https://github.com/lichess-org/flutter-chessground)
  (GPL-3.0)
- Opening names and book positions from
  [lichess-org/chess-openings](https://github.com/lichess-org/chess-openings)
  (CC0); more book positions from [Scid](https://scid.sourceforge.net)'s
  `scid.eco` by Shane Hudson (GPL) and the
  [Lichess game database](https://database.lichess.org) (CC0); combined by
  `tool/build_openings.dart`
- Move and capture sounds from [Kenney](https://kenney.nl)'s Impact Sounds
  (CC0; see `assets/sounds/README.md`)
- The [Archivo](https://github.com/Omnibus-Type/Archivo) typeface (SIL Open
  Font License 1.1; see `assets/fonts/Archivo-OFL.txt`)

Move classification is adapted from
[WintrChess](https://github.com/WintrCat/wintrchess) by WintrCat (GPL-3.0).
Accuracy follows [Lichess's published method](https://lichess.org/page/accuracy),
reimplemented (no Lichess code is included).
