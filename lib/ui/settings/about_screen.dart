/// About: licence, source and credits (GPL obligations, CLAUDE.md).
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

/// Public repository; set when it is published (before any store upload).
const sourceUrl = 'https://github.com/bos288/chess-review';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget credit(String name, String detail) => ListTile(
      dense: true,
      title: Text(name, style: text.titleSmall),
      subtitle: Text(detail),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        children: [
          Text('Chess Review', style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Reviews your finished chess.com games with Stockfish, entirely '
            'on this phone. Not affiliated with or endorsed by chess.com.',
            style: text.bodyLarge?.copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: 32),
          SectionCard(
            title: 'Licence',
            children: [
              const ListTile(
                title: Text('GNU General Public License v3 or later'),
                subtitle: Text(
                  'You may share and change this app under its terms',
                ),
              ),
              const ListTile(
                title: Text('Source code'),
                subtitle: Text(sourceUrl),
              ),
              ListTile(
                title: const Text('All open-source licences'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Chess Review',
                ),
              ),
            ],
          ),
          SectionCard(
            title: 'Credits',
            children: [
              credit(
                'Stockfish',
                'Chess engine, GPL-3.0 (stockfishchess.org), '
                    'via lichess\'s multistockfish package (GPL-3.0)',
              ),
              credit(
                'dartchess and chessground',
                'Chess rules and the board, by lichess (GPL-3.0)',
              ),
              credit(
                'Pieces',
                'cburnett piece set by Colin M.L. Burnett (GPL-2.0+)',
              ),
              credit(
                'Openings',
                'lichess-org/chess-openings and the Lichess game database (CC0); '
                    'Scid by Shane Hudson (GPL)',
              ),
              credit('Sounds', 'Impact Sounds by Kenney, kenney.nl (CC0)'),
              credit(
                'Typeface',
                'Archivo by Omnibus-Type (SIL Open Font License 1.1)',
              ),
              credit(
                'Move classification',
                'Adapted from WintrChess by WintrCat (GPL-3.0)',
              ),
              credit(
                'Accuracy',
                'Lichess\'s published accuracy method, reimplemented',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
