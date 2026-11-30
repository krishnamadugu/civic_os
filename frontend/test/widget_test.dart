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

Future<void> finishDemoSignIn(
  WidgetTester tester, {
  bool checkWrongCode = false,
}) async {
  await tester.tap(find.text('Use test credentials'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue to verification'));
  await tester.pumpAndSettle();
  final code = find.widgetWithText(TextField, 'One-time code');
  if (checkWrongCode) {
    await tester.enterText(code, '00000');
    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the six-digit demo code.'), findsOneWidget);
  }
  await tester.enterText(code, '000000');
  await tester.tap(find.text('Verify and continue'));
  await tester.pumpAndSettle();
}

Future<void> openDemoWorkspace(WidgetTester tester, DemoApi api) async {
  await tester.pumpWidget(CivicOS(api: api));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
  await finishDemoSignIn(tester);
}

void main() {
  testWidgets(
    'public home requires credentials and code to open a listing journey',
    (tester) async {
      tester.view.physicalSize = const Size(390, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final previous = readJourneyState();
      addTearDown(() => writeJourneyState(previous ?? '{}'));
      await tester.pumpWidget(CivicOS(api: DemoApi()));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsNothing);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to verification'));
      await tester.pumpAndSettle();
      expect(
        find.text('Use the test email and password shown below.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Browse demo listings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Flats'));
      await tester.tap(find.text('Flats'));
      await tester.pumpAndSettle();
      expect(find.text('Garden Lane Plot'), findsNothing);
      final listing = find.text('View Deccan Terrace Flat');
      await tester.ensureVisible(listing);
      await tester.tap(listing);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in to plan this property'));
      await tester.pumpAndSettle();
      await finishDemoSignIn(tester, checkWrongCode: true);
      expect(find.text('Hyderabad district portal'), findsOneWidget);
      expect(
        find.text('2. Telangana RERA, promoter and approvals'),
        findsOneWidget,
      );
    },
  );

  testWidgets('a captain becomes bookable after the demo review checks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final previous = readJourneyState();
    const providerKey = 'civicos.demo-partners.v1';
    final previousProviders = readJourneyState(key: providerKey);
    writeJourneyState('{}');
    writeJourneyState('[]', key: providerKey);
    addTearDown(() {
      writeJourneyState(previous ?? '{}');
      writeJourneyState(previousProviders ?? '[]', key: providerKey);
    });

    Future<void> tapText(String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();
    expect(find.text('Become a partner'), findsOneWidget);
    expect(find.text('Become a CivicOS partner'), findsOneWidget);
    await tapText('Apply as a partner');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Fictional display name'),
      'Demo Harbor Desk',
    );
    await tapText('Submit demo application');
    expect(find.text('Choose sample evidence'), findsNWidgets(3));
    await tapText('Use sample evidence');
    await tapText('Submit demo application');
    await tapText('Sign in');
    await finishDemoSignIn(tester);
    await openWorkspacePage(tester, 'Property partners');
    expect(find.text('Demo Harbor Desk'), findsOneWidget);
    await tapText('Review');
    final approve = find.widgetWithText(FilledButton, 'Approve demo provider');
    expect(tester.widget<FilledButton>(approve).onPressed, isNull);
    await tapText('Identity reviewed');
    await tapText('Service references reviewed');
    expect(tester.widget<FilledButton>(approve).onPressed, isNull);
    await tapText('Previous work reviewed');
    await tapText('Approve demo provider');
    expect(find.text('Demo Harbor Desk'), findsNWidgets(2));
    await openWorkspacePage(tester, 'Property Concierge');
    await tapText('Asha · Riverbank Desk');
    await tapText('Demo Harbor Desk');
    await tapText('Choose date and save demo request');
    await tapText('OK');
    expect(find.text('Captain · Demo Harbor Desk'), findsOneWidget);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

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
    await openDemoWorkspace(tester, DemoApi());
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Close navigation'));
    await tap(find.text('Guntur'));
    await tap(find.text('Kakinada').last);
    expect(find.text('Kakinada · District guidance'), findsOneWidget);
    await tap(find.byTooltip('Open navigation'));
    await openWorkspacePage(tester, 'Government process');
    expect(find.text('Kakinada district portal'), findsOneWidget);
    expect(find.text('Guntur municipal services'), findsNothing);
    await openWorkspacePage(tester, 'Current rules');
    expect(find.text('Kakinada regulations and services'), findsOneWidget);
    expect(find.text('Active CivicOS rules'), findsNothing);
    await openWorkspacePage(tester, 'Government process');
    expect(find.text('0 of 9 stages resolved'), findsOneWidget);
    expect(find.text('Land visit'), findsOneWidget);
    await tap(find.text('1. Land visit'));
    await tap(
      find.widgetWithText(DropdownButtonFormField<String>, 'Stage progress'),
    );
    await tap(find.text('Complete').last);
    expect(find.text('1 of 9 stages resolved'), findsOneWidget);
    expect(find.text('Sale deed and title checks'), findsOneWidget);
    await tap(find.text('1. Land visit'));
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
    await tap(find.text('Andhra Pradesh'));
    await tap(find.text('Telangana').last);
    await tap(find.text('Hyderabad'));
    await tap(find.text('Jagtial').last);
    expect(find.text('Jagtial district portal'), findsOneWidget);
    expect(find.text('Status · Pickup recorded'), findsNothing);
    await tap(find.text('Open Government process'));
    expect(
      find.text('5. Telangana land records and ownership update'),
      findsOneWidget,
    );
    expect(
      find.text('7. Engineer drawings and BuildNow approvals'),
      findsOneWidget,
    );
    await openWorkspacePage(tester, 'Current rules');
    expect(find.text('Telangana eGazette'), findsOneWidget);
    expect(find.text('Andhra Pradesh Gazette'), findsNothing);
    await tap(find.text('Telangana'));
    await tap(find.text('Andhra Pradesh').last);
    await openWorkspacePage(tester, 'Property Concierge');
    expect(find.text('Kakinada district portal'), findsOneWidget);
    expect(find.text('Status · Pickup recorded'), findsOneWidget);
    if (kIsWeb) {
      await tester.pumpWidget(const SizedBox.shrink());
      await openDemoWorkspace(tester, DemoApi());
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
    await openDemoWorkspace(tester, api);
    await tester.pumpAndSettle();
    for (final (title, _) in destinations) {
      await openWorkspacePage(tester, title);
      final page = find.byKey(
        PageStorageKey(destinations.indexWhere((d) => d.$1 == title)),
      );
      final openWidth = tester.getSize(page).width;
      final selector = find.widgetWithText(AppBar, 'District');
      final stateSelector = find.widgetWithText(AppBar, 'State');
      expect(selector, findsOneWidget, reason: title);
      expect(stateSelector, findsOneWidget, reason: title);
      await tester.tap(find.byTooltip('Close navigation'));
      await tester.pumpAndSettle();
      expect(tester.getSize(page).width, wide.width, reason: title);
      expect(tester.getSize(page).width, greaterThan(openWidth), reason: title);
      for (final width in [820.0, 360.0]) {
        tester.view.physicalSize = Size(width, 780);
        await tester.pumpAndSettle();
        expect(tester.getSize(page).width, width, reason: title);
        expect(selector, findsOneWidget, reason: '$title at $width px');
        expect(stateSelector, findsOneWidget, reason: '$title at $width px');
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
    await openDemoWorkspace(tester, DemoApi());
    await tester.pumpAndSettle();
    expect(find.text('CivicOS'), findsOneWidget);
    final dashboard = find.widgetWithText(Card, 'Saved properties');
    final openWidth = tester.getSize(dashboard).width;
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'My properties'), findsNothing);
    expect(tester.getSize(dashboard).width, greaterThan(1500));
    expect(tester.getSize(dashboard).width, greaterThan(openWidth + 200));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    for (final (tab, heading) in [
      ('Current rules', 'Active CivicOS rules'),
      ('Government process', 'Plan your property journey'),
      ('CivicOS tutorial', 'Step 1 of 6'),
    ]) {
      final tile = find.widgetWithText(ListTile, tab);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(heading), findsOneWidget);
    }
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 6'), findsOneWidget);
    expect(find.text('Open Digital twin'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Explore a rule change'));
    await tester.pumpAndSettle();
    expect(find.text('Step 6 of 6'), findsOneWidget);
    expect(find.text('Back to dashboard'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Create the demo property'));
    await tester.pumpAndSettle();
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
    await openDemoWorkspace(tester, api);
    await tester.pumpAndSettle();
    await openWorkspacePage(tester, 'Create property');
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
    await openDemoWorkspace(tester, api);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Preflight report'));
    await tester.tap(find.text('Preflight report'));
    await tester.pumpAndSettle();

    expect(find.text('Preflight has blockers'), findsOneWidget);
    expect(find.text('Example plot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('starts owned-property paperwork with a document upload', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi();
    final previous = readJourneyState();
    addTearDown(() => writeJourneyState(previous ?? '{}'));
    await tester.pumpWidget(CivicOS(api: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add an existing property'));
    await tester.pumpAndSettle();
    await finishDemoSignIn(tester);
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
    expect(find.text('Paperwork for an existing property'), findsOneWidget);
    expect(find.text('Document plot'), findsOneWidget);
    expect(find.text('Choose a captain'), findsOneWidget);
    await tester.tap(find.text('Manage property documents'));
    await tester.pumpAndSettle();
    expect(find.text('Upload synthetic text'), findsOneWidget);
    await tester.tap(find.text('Track paperwork with a captain'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a captain'), findsOneWidget);
  });

  testWidgets('signed-in users can browse and plan sample properties', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final previous = readJourneyState();
    addTearDown(() => writeJourneyState(previous ?? '{}'));
    await openDemoWorkspace(tester, DemoApi());
    await openWorkspacePage(tester, 'Browse properties');
    final plotCard = find.widgetWithText(Card, 'Garden Lane Plot');
    final originalSize = tester.getSize(plotCard);
    await tester.tap(find.text('Land'));
    await tester.pumpAndSettle();
    expect(tester.getSize(plotCard), originalSize);
    await tester.tap(find.text('View Garden Lane Plot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan this property'));
    await tester.pumpAndSettle();
    expect(find.text('1. Land visit'), findsOneWidget);
    expect(find.text('Sign in to CivicOS'), findsNothing);
  });
}
