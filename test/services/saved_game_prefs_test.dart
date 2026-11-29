import 'package:bloxie/services/storage/prefs_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/prefs.dart';

void main() {
  late PrefsRepository prefs;
  setUp(() async => prefs = await makePrefs());

  test('has no saved game by default', () {
    expect(prefs.savedGame, isNull);
  });

  test('stores and clears a saved game', () async {
    await prefs.setSavedGame('{"v":1}');
    expect(prefs.savedGame, '{"v":1}');
    await prefs.clearSavedGame();
    expect(prefs.savedGame, isNull);
  });
}
