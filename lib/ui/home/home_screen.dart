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
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const FadeRise(child: _HeroBoard()),
          const SizedBox(height: 20),
          _Inset(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'See where your chess.com games were won and lost',
                  style: text.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'Stockfish checks every move on this phone, marks the '
                  'mistakes and gives each player an accuracy.',
                  style: text.bodyLarge?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _Inset(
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

/// Page margins around everything but the board, with the entrance.
class _Inset extends StatelessWidget {
  const _Inset({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeRise(
    index: index,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: child,
    ),
  );
}

/// What a review looks like: Legall's mate after 5. Nxe5, a brilliant
/// queen sacrifice, with its badge. The board is larger than the screen, so
/// it runs off both sides, and it fades into the page below.
class _HeroBoard extends StatelessWidget {
  const _HeroBoard();

  static const _fen =
      'rn1qkbnr/ppp2p1p/3p2p1/4N3/2B1P1b1/2N5/PPPP1PPP/R1BQK2R b KQkq - 0 5';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final height = (MediaQuery.sizeOf(context).height * 0.36).clamp(
      200.0,
      360.0,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.max(c.maxWidth * 1.25, height * 1.3).floorToDouble();
        final sq = size / 8;
        final badge = sq * 0.5;
        // e5 (file 4, rank 4 from White's side) sits mid-screen.
        final left = (c.maxWidth / 2 - 4.5 * sq).clamp(c.maxWidth - size, 0.0);
        final top = (height / 2 - 3.5 * sq).clamp(height - size, 0.0);
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: left,
                top: top,
                child: ExcludeSemantics(
                  child: StaticChessboard(
                    size: size,
                    orientation: Side.white,
                    fen: _fen,
                    lastMove: Move.parse('f3e5'),
                    settings: const StaticChessboardSettings(
                      colorScheme: slateBoard,
                      enableCoordinates: false,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: left + 5 * sq - badge * 0.7,
                top: top + 3 * sq - badge * 0.3,
                child: LabelBadge(MoveLabel.brilliant, size: badge),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.6, 0.95],
                      colors: [context.colors.page.withValues(alpha: 0), context.colors.page],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 0,
                child: Text(
                  '5. Nxe5, Legall\'s queen sacrifice',
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
