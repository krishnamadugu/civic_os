import 'package:civicos_frontend/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class DemoApi extends CivicApi {
  Json? saved;

  @override
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    if (path == 'rules') return {'as_of': '2026-11-29', 'rules': <Json>[]};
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
          'preflight_note':
              'The proposed scheme exceeds the geometric envelope.',
        },
        'results': <Json>[],
      };
    }
    return [if (saved != null) saved];
  }
}

void main() {
  testWidgets('closes navigation and opens the three guide pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(find.text('My properties'), findsNothing);
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    for (final (tab, heading) in [
      ('Current rules', 'Active CivicOS rules'),
      ('Government process', '1. Confirm the parcel and planning authority'),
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
