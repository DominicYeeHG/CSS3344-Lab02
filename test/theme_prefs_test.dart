import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:style_ts/main.dart';
import 'package:style_ts/theme.dart';
import 'package:style_ts/theme_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'theme preference defaults to dark and round-trips both values',
    () async {
      const storage = FlutterSecureStorage();
      const key = 'app_theme_mode';
      expect(await ThemePrefs.loadThemeMode(), ThemeMode.dark);

      await ThemePrefs.saveThemeMode(false);
      expect(await storage.read(key: key), 'light');
      expect(await ThemePrefs.loadThemeMode(), ThemeMode.light);

      await ThemePrefs.saveThemeMode(true);
      expect(await storage.read(key: key), 'dark');
      expect(await ThemePrefs.loadThemeMode(), ThemeMode.dark);
    },
  );

  testWidgets('saved theme controls startup brightness and background', (
    tester,
  ) async {
    await ThemePrefs.saveThemeMode(false);
    final mode = await ThemePrefs.loadThemeMode();
    await tester.pumpWidget(StyleApp(initialThemeMode: mode));
    final context = tester.element(find.byType(Scaffold));
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor.computeLuminance(), greaterThan(0.8));
    expect(theme.colorScheme.onSurface.computeLuminance(), lessThan(0.1));
    expect(theme.colorScheme.primary, AppColors.brand);
  });
}
