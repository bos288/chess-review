/// About: licence, source and credits (GPL obligations, CLAUDE.md).
library;

import 'package:material_ui/material_ui.dart';

/// Public repository; set when it is published (before any store upload).
const sourceUrl = 'https://github.com/bos288/chess-review';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget credit(String name, String detail) =>
        ListTile(dense: true, title: Text(name), subtitle: Text(detail));

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            title: Text('Chess Review', style: text.titleLarge),
            subtitle: const Text(
                'Reviews your finished chess.com games with Stockfish, entirely '
                'on this phone. Not affiliated with or endorsed by chess.com.'),
          ),
          ListTile(
            title: const Text('Licence'),
            subtitle: Text(
                'GNU General Public License v3 or later. You may share and '
                'change this app under its terms.'
                '${sourceUrl.isEmpty ? '' : '\nSource code: $sourceUrl'}'),
          ),
          const Divider(),
          ListTile(title: Text('Credits', style: text.titleMedium)),
          credit('Stockfish', 'Chess engine, GPL-3.0 (stockfishchess.org), '
              'via lichess\'s multistockfish package (GPL-3.0)'),
          credit('dartchess and chessground',
              'Chess rules and the board, by lichess (GPL-3.0)'),
          credit('Pieces', 'cburnett piece set by Colin M.L. Burnett (GPL-2.0+)'),
          credit('Openings', 'lichess-org/chess-openings (CC0)'),
          credit('Sounds',
              '"sfx" set by Enigmahack, from Lichess (AGPL-3.0-or-later)'),
          credit('Move classification',
              'Adapted from WintrChess by WintrCat (GPL-3.0)'),
          credit('Accuracy', 'Lichess\'s published accuracy method, '
              'reimplemented'),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('All open-source licences'),
            onTap: () => showLicensePage(
                context: context, applicationName: 'Chess Review'),
          ),
        ],
      ),
    );
  }
}
