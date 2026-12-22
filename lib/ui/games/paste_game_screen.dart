/// Analyse a game from its PGN: for a game chess.com hasn't published yet.
/// Explains where to get the PGN, and lists the games pasted before.
library;

import 'package:flutter/services.dart' show Clipboard;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/models.dart';
import '../../chesscom/pasted_game.dart';
import '../../providers.dart';
import '../theme/app_theme.dart';
import 'game_list.dart';

class PasteGameScreen extends ConsumerStatefulWidget {
  const PasteGameScreen({super.key, required this.username});

  /// Whose side the board is shown from, if they played.
  final String username;

  @override
  ConsumerState<PasteGameScreen> createState() => _PasteGameScreenState();
}

class _PasteGameScreenState extends ConsumerState<PasteGameScreen> {
  final _pgn = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pgn.dispose();
    super.dispose();
  }

  Future<void> _analyse() async {
    if (_pgn.text.trim().isEmpty) {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      final copied = data?.text?.trim() ?? '';
      if (copied.isEmpty) {
        setState(() => _error = 'Nothing copied yet. Copy the PGN first.');
        return;
      }
      _pgn.text = copied;
    }
    final ChessComGame game;
    try {
      game = gameFromPgn(_pgn.text);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    // The field itself, or the keyboard is back when the review closes.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _error = null;
      _pgn.clear();
    });
    final name = widget.username.toLowerCase();
    final played = [
      game.white,
      game.black,
    ].any((p) => p.username.toLowerCase() == name);
    await context.push(
      '/review/${game.id}',
      extra: (game, played ? widget.username : game.white.username),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pasted = ref.watch(pastedGamesProvider).value ?? const [];
    final analysed = ref.watch(completeAnalysesProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('Analyse from PGN')),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Just finished a game?', style: text.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'New games usually reach your list within minutes, but '
                  'chess.com can take longer. To analyse one now, copy its '
                  'PGN, the text record of the moves:',
                  style: text.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                const _Step(1, 'Open the finished game in the chess.com app.'),
                // Confirmed on an iPhone (December 2026), not on Android.
                const _Step(2, 'Tap the magnifying glass at the top right.'),
                const _Step(3, 'Tap Options at the bottom, then Share.'),
                const _Step(4, 'Tap Copy.'),
                const _Step(5, 'Come back here and tap the button below.'),
                if (Theme.of(context).platform == TargetPlatform.android)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Menu looks different? Look for Export PGN under More.',
                      style: text.bodySmall,
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pgn,
                  minLines: 3,
                  maxLines: 6,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: text.bodySmall,
                  decoration: InputDecoration(
                    labelText: 'PGN',
                    alignLabelWithHint: true,
                    errorText: _error,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _analyse,
                  child: Text(
                    _pgn.text.trim().isEmpty ? 'Paste and analyse' : 'Analyse',
                  ),
                ),
              ],
            ),
          ),
          if (pasted.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 4),
              child: Text('Pasted games', style: text.titleSmall),
            ),
            for (final (game, username) in pasted)
              GameTile(
                game: game,
                username: username,
                analysed: analysed.contains(game.id),
              ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.label);

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '$number',
            style: displayStyle(18, color: context.colors.accentText),
          ),
        ),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}
