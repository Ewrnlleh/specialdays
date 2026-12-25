import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:specialdays/app.dart';
import 'package:specialdays/core/theme/app_theme.dart';
import 'package:specialdays/core/utils/day_labels.dart';
import 'package:specialdays/repositories/special_days_repository.dart';
import 'package:specialdays/services/local_asset_service.dart';
import 'package:specialdays/services/remote_holiday_service.dart';
import 'package:specialdays/services/storage_service.dart';

import '../tool/update_index.dart';

/// The page that is up while the app loads, and that search engines read.
void main() {
  String read(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');
  final page = read('web/index.html');

  test('lists the same days as the app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final catalog = await SpecialDaysRepository(
      localAssetService: LocalAssetService(),
      remoteHolidayService: RemoteHolidayService(),
      storageService: StorageService(await SharedPreferences.getInstance()),
    ).loadCatalog();

    expect(
      [
        for (final row in RegExp(
          r'datetime="([\d-]+)">.*?</td><td>(.*?)</td><td>(.*?)</td>',
        ).allMatches(page))
          '${row[1]} ${row[2]}, ${row[3]}',
      ],
      equals([
        for (final day in catalog.days)
          '${day.date.toIso8601String().substring(0, 10)} ${day.title}, '
              '${day.kindLabel}',
      ]),
      reason: 'Out of date. Run: dart run tool/update_index.dart',
    );
    expect(
        page, equals(withDays(page, read(LocalAssetService.defaultAssetPath))));
    expect(page, contains('>1 Ocak Cuma</time></td><td>Yılbaşı</td>'));
  });

  test('has the title that the app keeps', () {
    expect(page, contains('<title>$siteTitle</title>'));
    expect(page, contains('property="og:title" content="$siteTitle"'));
    expect(page, contains('name="twitter:title" content="$siteTitle"'));
  });

  String css(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  test('colours the browser and the installed app like the site', () {
    const c = CalendarColors.light;
    final manifest =
        jsonDecode(read('web/manifest.json')) as Map<String, dynamic>;
    expect(page, contains('name="theme-color" content="${css(c.wallDeep)}"'));
    expect(manifest['theme_color'], equals(css(c.wallDeep)));
    expect(manifest['background_color'], equals(css(c.wall)));
  });

  test('is painted in the colours of the app', () {
    for (final (selector, c) in [
      (':root', CalendarColors.light),
      ('.dark', CalendarColors.dark),
    ]) {
      final rule =
          RegExp('^ *${RegExp.escape(selector)} \\{([^}]*)\\}', multiLine: true)
              .firstMatch(page)![1]!;
      expect(
        {
          for (final line in RegExp(r'--([\w-]+): (#\w+);').allMatches(rule))
            line[1]!: line[2]!,
        },
        equals({
          'wall': css(c.wall),
          'wall-deep': css(c.wallDeep),
          'on-wall': css(c.onWall),
          'paper': css(c.paper),
          'edge': css(c.paperEdge),
          'line': css(c.line),
          'ink': css(c.ink),
          'ink-soft': css(c.inkSoft),
          'holiday': css(c.holiday),
          'holiday-text': css(c.holidayText),
        }),
      );
    }
  });
}
