import 'package:civicos_frontend/main.dart';
import 'package:civicos_frontend/journey_storage.dart'
    if (dart.library.js_interop) 'package:civicos_frontend/journey_storage_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class DemoApi extends CivicApi {
  Json? saved;

  @override
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    if (path == 'rules') return {'as_of': '2026-11-29', 'rules': <Json>[]};
    if (path == 'properties/demo/documents') {
      return {'documents': [], 'checks': []};
    }
    if (path == 'properties/demo/registration') {
      return {
        'steps': [],
        'graph': {'edges': []},
        'authority_url': 'https://example.com',
      };
    }
    if (path == 'amendment') {
      return {
        'effective_from': '2026-07-01',
        'changes': [],
        'projected_changes': [],
      };
    }
    if (path == 'sources') {
      return {'synthetic_archives': [], 'official_research': []};
    }
    if (path == 'properties/document-preview') {
      return {
        'name': 'Document plot',
        'facts': {
          'plot_area': {'value': '120', 'unit': 'yd2'},
        },
        'warnings': {'width': 'Records disagree.'},
      };
    }
    if (method == 'POST') {
      saved = {'id': 'demo', 'profile': body};
      return saved;
    }
    if (path == 'properties/demo/report') {
      return {
        'property': saved!['profile']['name'],
        'overall': 'violated',
        'as_of': '2026-11-29',
        'geometry': {
          'status': 'calculated',
          'plot_width_m': 9,
          'plot_depth_m': 11,
          'left_m': 1,
          'front_m': 2,
          'envelope_width_m': 7,
          'envelope_depth_m': 8,
          'preflight_note':
              'The proposed scheme exceeds the geometric envelope.',
        },
        'results': <Json>[],
      };
    }
    return [if (saved != null) saved];
  }
}

Future<void> openWorkspacePage(WidgetTester tester, String title) async {
  final item = find.widgetWithText(ListTile, title);
  final navigation = find.descendant(
    of: find.byType(ListView),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(item, 120, scrollable: navigation);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tracks district journeys and simulates a concierge pickup', (
    tester,
  ) async {
    final originalState = readJourneyState();
    writeJourneyState('{}');
    addTearDown(() => writeJourneyState(originalState ?? '{}'));
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await openWorkspacePage(tester, 'Government process');
    await tap(find.text('Guntur'));
    await tap(find.text('Kakinada').last);
    expect(find.text('Kakinada district portal'), findsOneWidget);
    expect(find.text('Guntur municipal services'), findsNothing);
    await openWorkspacePage(tester, 'Current rules');
    expect(find.text('Kakinada regulations and services'), findsOneWidget);
    expect(find.text('Active CivicOS rules'), findsNothing);
    await openWorkspacePage(tester, 'Government process');
    await tap(find.text('2. Sale deed and title checks'));
    await tap(find.text('Request help obtaining it').first);
    expect(
      find.text('Added to your local concierge checklist.'),
      findsOneWidget,
    );

    await tap(find.text('Buy land / self-construction'));
    await tap(find.text('Buy a flat').last);
    expect(find.text('2. Project, promoter and approvals'), findsOneWidget);
    await tap(find.text('Buy a flat'));
    await tap(find.text('Buy a completed house').last);
    expect(find.text('3. Existing approvals and dues'), findsOneWidget);
    await tap(find.text('Buy a completed house'));
    await tap(find.text('Buy land / self-construction').last);
    await tap(find.text('Open Property Concierge'));
    expect(find.text('Encumbrance certificate (EC)'), findsOneWidget);
    await tap(find.text('Choose date and save demo request'));
    await tap(find.text('OK'));
    expect(find.text('Status · Request saved'), findsOneWidget);
    await tap(find.text('Simulate next service update'));
    expect(find.text('Status · Pickup recorded'), findsOneWidget);
    await tap(find.text('Open Government process'));
    await tap(find.text('Open Property Concierge'));
    expect(find.text('Status · Pickup recorded'), findsOneWidget);
    if (kIsWeb) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(CivicOS(api: DemoApi()));
      await tester.pumpAndSettle();
      await openWorkspacePage(tester, 'Property Concierge');
      expect(find.text('Kakinada district portal'), findsOneWidget);
      expect(find.text('Encumbrance certificate (EC)'), findsOneWidget);
      expect(find.text('Status · Pickup recorded'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('every workspace page reflows from wide desktop to phone', (
    tester,
  ) async {
    const wide = Size(1600, 1100);
    tester.view.physicalSize = wide;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi()
      ..saved = {
        'id': 'demo',
        'profile': {'name': 'Example plot', 'jurisdiction': 'guntur_demo'},
      };
    await tester.pumpWidget(CivicOS(api: api));
    await tester.pumpAndSettle();
    for (final (title, _) in destinations) {
      await openWorkspacePage(tester, title);
      final page = find.byKey(
        PageStorageKey(destinations.indexWhere((d) => d.$1 == title)),
      );
      final openWidth = tester.getSize(page).width;
      await tester.tap(find.byTooltip('Close navigation'));
      await tester.pumpAndSettle();
      expect(tester.getSize(page).width, wide.width, reason: title);
      expect(tester.getSize(page).width, greaterThan(openWidth), reason: title);
      for (final width in [820.0, 360.0]) {
        tester.view.physicalSize = Size(width, 780);
        await tester.pumpAndSettle();
        expect(tester.getSize(page).width, width, reason: title);
        expect(find.text('Could not load the workspace'), findsNothing);
        expect(tester.takeException(), isNull, reason: '$title at $width px');
      }
      tester.view.physicalSize = wide;
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
    }
  });
  testWidgets('closes navigation and opens the three guide pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();
    final dashboard = find.widgetWithText(Card, 'Saved properties');
    final openWidth = tester.getSize(dashboard).width;
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(find.text('My properties'), findsNothing);
    expect(tester.getSize(dashboard).width, greaterThan(1500));
    expect(tester.getSize(dashboard).width, greaterThan(openWidth + 200));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    for (final (tab, heading) in [
      ('Current rules', 'Active CivicOS rules'),
      ('Government process', 'Plan your property journey'),
      ('CivicOS tutorial', '1. Create the demo property'),
    ]) {
      final tile = find.widgetWithText(ListTile, tab);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(heading), findsOneWidget);
    }
    await tester.tap(find.text('Open Create property'));
    await tester.pumpAndSettle();
    expect(find.text('Fill the 120 sq yd example'), findsOneWidget);
    await tester.tap(find.text('Fill the 120 sq yd example'));
    await tester.pumpAndSettle();
    final name = find.widgetWithText(TextFormField, 'Property label');
    await tester.enterText(name, 'Unsaved property');
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved property'), findsOneWidget);
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved property'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('creates the synthetic 120 square yard profile', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi();
    await tester.pumpWidget(CivicOS(api: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a property'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill the 120 sq yd example'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save property'));
    await tester.tap(find.text('Save property'));
    await tester.pumpAndSettle();
    expect(api.saved?['profile']['facts']['plot_area']['value'], '120');
    expect(find.text('Digital twin'), findsWidgets);
    expect(find.text('Guntur · Synthetic demonstration'), findsOneWidget);
  });
  testWidgets('mobile dashboard opens the only saved property report', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = DemoApi()
      ..saved = {
        'id': 'demo',
        'profile': {'name': 'Example plot', 'jurisdiction': 'guntur_demo'},
      };
    await tester.pumpWidget(CivicOS(api: api));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Preflight report'));
    await tester.tap(find.text('Preflight report'));
    await tester.pumpAndSettle();

    expect(find.text('Preflight has blockers'), findsOneWidget);
    expect(find.text('Example plot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('reviews document suggestions before saving confirmed fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi();
    await tester.pumpWidget(CivicOS(api: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a property'));
    await tester.pumpAndSettle();
    expect(find.text('Upload documents'), findsOneWidget);
    await tester.tap(find.text('Try a sample document'));
    await tester.pumpAndSettle();
    expect(find.text('Review suggested details'), findsOneWidget);
    expect(find.textContaining('Records disagree'), findsOneWidget);
    expect(api.saved, isNull);
    await tester.ensureVisible(find.text('Use these details'));
    await tester.tap(find.text('Use these details'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save property'));
    await tester.tap(find.text('Save property'));
    await tester.pumpAndSettle();
    final profile = api.saved?['profile'] as Json;
    expect(profile['name'], 'Document plot');
    expect(profile['jurisdiction'], 'unconfirmed');
    expect(profile['facts'], {
      'plot_area': {
        'value': '120',
        'unit': 'yd2',
        'provenance': 'user_confirmed',
      },
    });
  });
}
