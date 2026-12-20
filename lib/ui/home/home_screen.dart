/// First launch only: asks for the user's own chess.com username, then
/// opens their profile. Afterwards the app starts on that profile.
library;

import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../providers.dart';
import '../review/move_labels.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../../app.dart';
import '../../chesscom/chesscom_api.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _username = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  /// Checks the account exists, remembers it as the user's own, and opens
  /// their profile in place of this screen.
  Future<void> _continue() async {
    final user = _username.text.trim();
    if (!validUsername.hasMatch(user) || _checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await ref.read(chessComApiProvider).archives(user);
    } on UserNotFound {
      setState(() {
        _checking = false;
        _error = 'There is no chess.com player called $user';
      });
      return;
    } catch (_) {
      setState(() {
        _checking = false;
        _error = "Couldn't reach chess.com. Check the connection and try again";
      });
      return;
    }
    await ref.read(settingsStoreProvider).setMyUsername(user);
    await ref.read(archiveRepositoryProvider).rememberUser(user);
    ref.invalidate(settingsProvider);
    if (mounted) context.go(profilePath(user));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Chess Review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const FadeRise(child: _HeroBoard()),
          const SizedBox(height: 24),
          FadeRise(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Review your chess.com games', style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Stockfish checks every move on this phone, marks the '
                  'mistakes and gives each player an accuracy. Start with '
                  'your chess.com username.',
                  style: text.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FadeRise(
            index: 2,
            child: ValueListenableBuilder(
              valueListenable: _username,
              builder: (context, value, _) {
                final ok = validUsername.hasMatch(value.text.trim());
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _username,
                      autocorrect: false,
                      enabled: !_checking,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Your chess.com username',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        errorText: _error,
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _continue(),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: ok && !_checking ? _continue : null,
                      child: _checking
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// What a review looks like: Legall's mate after 5. Nxe5, a brilliant
/// queen sacrifice, with its badge on the board.
class _HeroBoard extends StatelessWidget {
  const _HeroBoard();

  static const _fen =
      'rn1qkbnr/ppp2p1p/3p2p1/4N3/2B1P1b1/2N5/PPPP1PPP/R1BQK2R b KQkq - 0 5';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(c.maxWidth, 280.0).floorToDouble();
        final sq = size / 8;
        final b = (sq * 0.6).clamp(18.0, 26.0);
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  children: [
                    StaticChessboard(
                      size: size,
                      orientation: Side.white,
                      fen: _fen,
                      lastMove: Move.parse('f3e5'),
                      settings: const StaticChessboardSettings(
                        colorScheme: slateBoard,
                        enableCoordinates: false,
                      ),
                    ),
                    // e5: file 4, rank 4 from White's side.
                    Positioned(
                      left: 5 * sq - b * 0.7,
                      top: 3 * sq - b * 0.3,
                      child: LabelBadge(MoveLabel.brilliant, size: b),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('5. Nxe5, Legall\'s queen sacrifice', style: text.labelMedium),
          ],
        );
      },
    );
  }
}
