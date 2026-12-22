import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Listed with the packages' licences in About.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Archivo',
    ], await rootBundle.loadString('assets/fonts/Archivo-OFL.txt'));
  });
  final container = ProviderContainer();
  // The app opens on the user's own profile; the welcome screen only until
  // they have entered their username.
  final me = (await container.read(settingsProvider.future)).myUsername;
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: ChessReviewApp(
        initialLocation: me == null ? '/welcome' : profilePath(me),
      ),
    ),
  );
}
