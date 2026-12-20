/// Hidden developer screen: analyse one FEN and show speed figures.
library;

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/engine_config.dart';
import '../../engine/nnue_installer.dart';
import '../../engine/uci_engine.dart';

class EngineDebugScreen extends StatefulWidget {
  const EngineDebugScreen({super.key});

  @override
  State<EngineDebugScreen> createState() => _EngineDebugScreenState();
}

class _EngineDebugScreenState extends State<EngineDebugScreen> {
  // Scholar's mate: White to move, Qxf7# mates in one. The engine must
  // report "best h5f7" and "mate 1".
  final _fen = TextEditingController(
    text: 'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4',
  );
  final _nodes = TextEditingController(text: '$standardNodeBudget');

  UciEngine? _engine;
  bool _fullNet = true;
  bool _busy = false;
  final _log = <String>[];

  @override
  void dispose() {
    _engine?.dispose();
    _fen.dispose();
    _nodes.dispose();
    super.dispose();
  }

  void _say(String s) {
    if (mounted) setState(() => _log.insert(0, s));
  }

  Future<UciEngine> _ensureEngine() async {
    final existing = _engine;
    if (existing != null) return existing;
    final sw = Stopwatch()..start();
    String? path;
    if (_fullNet) {
      _say('Installing network (first launch only)…');
      path = await installNnue();
      _say('Network ready in ${sw.elapsedMilliseconds} ms: $path');
    }
    final engine = UciEngine(await StockfishProcess.start(nnuePath: path));
    await engine.configure(threads: defaultThreads());
    if (!mounted) {
      // Left the screen while the engine was starting: don't leak it, or no
      // other engine can start.
      await engine.dispose();
      throw const AnalysisCancelled();
    }
    _say(
      'Engine started (${_fullNet ? "full" : "light"} net, '
      '${defaultThreads()} threads) in ${sw.elapsedMilliseconds} ms',
    );
    return _engine = engine;
  }

  int _runs = 0;

  Future<void> _run() async {
    // The disabled button only takes effect after the next frame, so a second
    // tap before then must not start a second search.
    if (_busy) return;
    final run = ++_runs;
    setState(() => _busy = true);
    try {
      final fen = _fen.text.trim();
      final position = Chess.fromSetup(Setup.parseFen(fen));
      final engine = await _ensureEngine();
      final r = await engine.analyse(fen, nodes: int.parse(_nodes.text));
      if (r.lines.isEmpty) {
        _say('No legal moves.');
        return;
      }
      final line = r.lines.first;
      // Show the line in SAN, which is easier to check by eye than UCI.
      final san = <String>[];
      Position pos = position;
      for (final uci in line.pv.take(8)) {
        final move = Move.parse(uci);
        if (move == null) break;
        final (next, s) = pos.makeSan(move);
        san.add(s);
        pos = next;
      }
      _say(
        '#$run · score ${line.score} (side to move) · depth ${line.depth} · '
        '${r.nodes} nodes · ${r.elapsed.inMilliseconds} ms · '
        '${r.nps ~/ 1000} knps\n'
        'best ${r.bestMove} · ${san.join(' ')}',
      );
    } catch (e) {
      _say('Error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleNet(bool full) async {
    await _engine?.dispose();
    _engine = null;
    setState(() => _fullNet = full);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Engine test')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _fen,
              decoration: const InputDecoration(labelText: 'FEN'),
              maxLines: 2,
            ),
            TextField(
              controller: _nodes,
              decoration: const InputDecoration(labelText: 'Nodes'),
              keyboardType: TextInputType.number,
            ),
            SwitchListTile(
              title: const Text('Full network'),
              subtitle: const Text('Off: small embedded network'),
              value: _fullNet,
              onChanged: _busy ? null : _toggleNet,
            ),
            FilledButton(
              onPressed: _busy ? null : _run,
              child: Text(_busy ? 'Analysing…' : 'Analyse'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final l in _log)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: SelectableText(l),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
