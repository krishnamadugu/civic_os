import 'package:civicos_frontend/main.dart';
import 'package:civicos_frontend/journey_storage.dart'
    if (dart.library.js_interop) 'package:civicos_frontend/journey_storage_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class DemoApi extends CivicApi {
  Json? saved;
  String? sessionRole;
  final applications = <Json>[
    {
      'id': 'sample-asha',
      'name': 'Asha · Jasmine Records Desk',
      'role': 'captain',
      'region': 'andhra',
      'status': 'verified',
      'summary': 'Ownership records and document handover.',
      'catalog_entry': true,
    },
  ];
  bool areaConflict = false;
  bool showRuleChange = false;
  bool ruleCandidate = false;
  String? ruleReviewer;
  List<Json> archives = [];
  final unavailablePaths = <String>{};
  List<Json> rules = [];
  Json? benefitRequest;
  bool olderRegistrationApi = false;
  Json documentRegister = {'documents': [], 'checks': []};

  @override
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    if (unavailablePaths.contains(path)) {
      throw http.ClientException('Failed to fetch');
    }
    if (path == 'listings') {
      return {
        'listings': [
          {
            'title': 'Jasmine Grove Plot',
            'region': 'andhra',
            'district': 'guntur',
            'journey': 'build',
            'details': '120 m² residential plot',
            'price': '₹28 lakh',
            'summary':
                'Practice comparing parcel details before planning a home.',
          },
          {
            'title': 'Deccan Terrace Flat',
            'region': 'telangana',
            'district': 'hyderabad',
            'journey': 'flat',
            'details': '2 bedrooms',
            'price': '₹68 lakh',
            'summary': 'Review the apartment handover checklist.',
          },
        ],
      };
    }
    if (path == 'session') return {'role': sessionRole};
    if (path == 'session/sign-in') {
      sessionRole = body?['email'] == 'admin@civicos.test' ? 'admin' : 'user';
      return {'role': sessionRole};
    }
    if (path == 'session/sign-out') {
      sessionRole = null;
      return {'role': null};
    }
    if (path == 'partners' && method == 'POST') {
      applications.add({
        ...body!,
        'id': 'partner-${applications.length}',
        'status': 'pending',
      });
      return {};
    }
    if (path == 'partners' || path == 'admin/partners') {
      return {
        'applications': [
          for (final application in applications)
            {
              for (final entry in application.entries)
                if (path == 'admin/partners' ||
                    !{'identity', 'work'}.contains(entry.key))
                  entry.key: entry.value,
            },
        ],
      };
    }
    if (path.startsWith('admin/partners/') && path.endsWith('/decision')) {
      applications.singleWhere(
        (item) => item['id'] == path.split('/')[2],
      )['status'] = body!['status'];
      return {};
    }
    if (path == 'rules') return {'as_of': '2026-11-29', 'rules': rules};
    if (path == 'properties/demo/documents') {
      return documentRegister;
    }
    if (path == 'properties/demo/registration') {
      return {
        if (!olderRegistrationApi) ...documentRegister,
        'steps': [
          {
            'id': 'collect',
            'title': 'Collect records',
            'suggested_dependencies': [],
            'suggested_next': true,
            'complete': false,
          },
          {
            'id': 'compare',
            'title': 'Compare records',
            'suggested_dependencies': ['collect'],
            'suggested_next': false,
            'complete': false,
          },
        ],
        'graph': {
          'edges': [
            {'from': 'collect', 'to': 'compare'},
          ],
        },
        'authority_url': 'https://example.com',
      };
    }
    if (path == 'amendment/import') {
      ruleCandidate = true;
      return {};
    }
    if (path == 'amendment/approve') {
      ruleReviewer = body?['reviewer'] as String?;
      return {};
    }
    if (path == 'amendment') {
      return {
        'effective_from': '2026-07-01',
        'candidate': ruleCandidate ? {} : null,
        'approval': ruleReviewer == null
            ? null
            : {
                'rule': {'reviewer': ruleReviewer},
              },
        'changes': [
          if (showRuleChange)
            {
              'clause': 'front',
              'before': {
                'page': 1,
                'text': 'SYNTHETIC ONLY. Proposed front setback: ge 2 m.',
              },
              'after': {
                'page': 1,
                'text': 'SYNTHETIC ONLY. Proposed front setback: ge 3 m.',
              },
            },
        ],
        'projected_changes': [],
      };
    }
    if (path == 'sources') {
      return {'synthetic_archives': archives, 'official_research': []};
    }
    if (path == 'properties/document-preview') {
      return {
        'name': 'Document plot',
        'facts': {
          'plot_area': {'value': '120', 'unit': 'yd2'},
          'depth': {'value': '11.15', 'unit': 'm'},
        },
        'warnings': {'width': 'Records disagree.'},
      };
    }
    if (path == 'benefits') {
      benefitRequest = body;
      return {
        'results': [
          {'status': 'violated'},
        ],
      };
    }
    if (method == 'POST') {
      saved = {'id': 'demo', 'profile': body};
      return saved;
    }
    if (path == 'properties/demo/report') {
      return {
        'property': saved!['profile']['name'],
        'overall': areaConflict ? 'conflicting_rules' : 'violated',
        'as_of': '2026-11-29',
        'geometry': {
          'status': 'calculated',
          'plot_width_m': 9,
          'plot_depth_m': 11,
          'left_m': 1,
          'front_m': 2,
          'envelope_width_m': 7,
          'envelope_depth_m': 8,
          if (areaConflict)
            'area_discrepancy': {
              'declared_area_m2': 85,
              'computed_area_m2': 99,
              'tolerance_m2': 0.1,
            }
          else
            'preflight_note':
                'The proposed scheme exceeds the geometric envelope.',
        },
        'results': <Json>[],
      };
    }
    return [if (saved != null) saved];
  }
}

Future<void> openWorkspaceNavigation(WidgetTester tester) async {
  final menu = find.byTooltip('Open navigation');
  if (menu.evaluate().isEmpty) return;
  await tester.tap(menu);
  await tester.pumpAndSettle();
}

Future<void> openWorkspacePage(WidgetTester tester, String title) async {
  await openWorkspaceNavigation(tester);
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
  bool admin = false,
}) async {
  if (admin) {
    await tester.enterText(
      find.widgetWithText(TextField, 'Demo email'),
      'admin@civicos.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Demo password'),
      'fixture-admin-passphrase',
    );
  } else {
    await tester.tap(find.text('Use test credentials'));
  }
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
  testWidgets('browser reload restores the workspace and property draft', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const keys = [
      'civicos.demo-session.v1',
      'civicos.workspace.v1',
      'civicos.property-draft.v1.new',
    ];
    for (final key in keys) {
      final old = readJourneyState(key: key);
      removeJourneyState(key: key);
      addTearDown(() {
        if (old == null) {
          removeJourneyState(key: key);
        } else {
          writeJourneyState(old, key: key);
        }
      });
    }
    writeJourneyState('active', key: keys.first);
    final api = DemoApi();

    Future<void> reload() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(CivicOS(api: api));
      await tester.pumpAndSettle();
    }

    await openDemoWorkspace(tester, api);
    await openWorkspacePage(tester, 'Create property');
    await tester.tap(find.text('Try a sample document'));
    await tester.pumpAndSettle();
    final area = find.byKey(const ValueKey('measurement-value-plot_area'));
    await tester.ensureVisible(area);
    await tester.enterText(area, '100.35');
    await tester.tap(
      find.byKey(const ValueKey('measurement-unit-plot_area-yd2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('m²').last);
    await tester.pumpAndSettle();

    await reload();
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Review suggested details'), findsOneWidget);
    expect(find.text('100.35'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('measurement-unit-plot_area-m2')),
      findsOneWidget,
    );
    expect(api.saved, isNull);
    final apply = find.text('Use these details');
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    final save = find.text('Save property');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(api.saved?['profile']['facts']['plot_area']['value'], '100.35');
    expect(readJourneyState(key: keys.last), isNull);

    await reload();
    expect(find.text('Digital twin'), findsWidgets);
    expect(find.text('Document plot'), findsWidgets);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await reload();
    expect(find.text('Sign in'), findsOneWidget);
  }, skip: !kIsWeb);

  testWidgets(
    'public home requires credentials and code to open a listing journey',
    (tester) async {
      tester.view.physicalSize = const Size(375, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final previous = readJourneyState();
      addTearDown(() => writeJourneyState(previous ?? '{}'));
      await tester.pumpWidget(CivicOS(api: DemoApi()));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsNothing);
      expect(find.text('Become a partner'), findsWidgets);
      final feature = find.text('See the setback example', skipOffstage: false);
      await Scrollable.ensureVisible(tester.element(feature), alignment: .3);
      await tester.pumpAndSettle();
      expect(find.text('Riverstone Plot · Updated rule'), findsOneWidget);
      await tester.tap(feature);
      await tester.pumpAndSettle();
      expect(find.text('The setback minimum rises by 1 m'), findsOneWidget);
      final plans = find.text('Plans and pricing', skipOffstage: false);
      for (final heading in [
        'What you can do with CivicOS',
        'Demo walkthrough',
      ]) {
        expect(
          tester.getTopLeft(find.text(heading, skipOffstage: false)).dy,
          lessThan(tester.getTopLeft(plans).dy),
        );
      }
      await tester.ensureVisible(plans);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Compare dated rule versions'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('₹499')).dy,
        greaterThan(
          tester.getTopLeft(find.text('Compare dated rule versions')).dy,
        ),
      );
      final plan = find.text('Preview a plot check');
      await tester.ensureVisible(plan);
      await tester.pumpAndSettle();
      await tester.tap(plan);
      await tester.pumpAndSettle();
      expect(find.text('2.5 m'), findsOneWidget);
      final earlier = find.text('Earlier rule', skipOffstage: false);
      await tester.ensureVisible(earlier);
      await tester.pumpAndSettle();
      await tester.tap(earlier);
      await tester.pumpAndSettle();
      expect(find.textContaining('Clears by 0.5 m'), findsOneWidget);
      await tester.tap(find.text('Updated rule'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Falls short by 0.5 m'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.semanticLabel ==
                  'Illustrative view of a vacant plot beside a road',
        ),
        findsOneWidget,
      );
      final drawing = find.byKey(const ValueKey('riverstone-setback-drawing'));
      expect(
        tester.getTopLeft(drawing).dy,
        greaterThan(tester.getBottomLeft(find.text('Updated rule')).dy),
      );
      final home = find.text(
        'See what changes for your plot',
        skipOffstage: false,
      );
      await tester.ensureVisible(home);
      await tester.pumpAndSettle();
      final records = find.text('Compare records', skipOffstage: false);
      await tester.ensureVisible(records);
      await tester.pumpAndSettle();
      await tester.tap(records);
      await tester.pumpAndSettle();
      final walkthrough = find.text('Try the walkthrough', skipOffstage: false);
      await tester.ensureVisible(walkthrough);
      await tester.pumpAndSettle();
      await tester.tap(walkthrough);
      await tester.pumpAndSettle();
      expect(find.text('162 m²'), findsOneWidget);
      final continueWalkthrough = find.text('Continue walkthrough').first;
      await tester.ensureVisible(continueWalkthrough);
      await tester.pumpAndSettle();
      await tester.tap(continueWalkthrough);
      await tester.pumpAndSettle();
      expect(find.text('2.5 m'), findsOneWidget);
      expect(find.text('162 m²').hitTestable(), findsNothing);
      final pickupStep = find.text('Plan a pickup');
      await tester.ensureVisible(pickupStep);
      await tester.pumpAndSettle();
      await tester.tap(pickupStep);
      await tester.pumpAndSettle();
      expect(find.text('Asha · Jasmine Records Desk'), findsOneWidget);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to verification'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the demo email and password.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text('Browse demo listings', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Browse demo listings', skipOffstage: false));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Flats', skipOffstage: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flats'));
      await tester.pumpAndSettle();
      expect(find.text('Jasmine Grove Plot'), findsNothing);
      final listing = find.text('Deccan Terrace Flat', skipOffstage: false);
      await tester.ensureVisible(listing);
      await tester.pumpAndSettle();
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

  testWidgets(
    'feature reveal animates inside the viewport and the wordmark scrolls home',
    (tester) async {
      tester.view.physicalSize = const Size(375, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(CivicOS(api: DemoApi()));
      await tester.pumpAndSettle();
      final heading = find.text(
        'See how a rule affects your plans',
        skipOffstage: false,
      );
      final position = Scrollable.of(tester.element(heading)).position;
      final visualTitle = find.text(
        'Riverstone Plot · Updated rule',
        skipOffstage: false,
      );
      double opacity() {
        final element = tester.element(visualTitle);
        final opacity = element.findAncestorWidgetOfExactType<Opacity>();
        return opacity!.opacity;
      }

      final entry = tester.getTopLeft(heading).dy - 840 + 90;
      final offscreenOpacity = opacity();
      final illustration = find.byKey(
        const ValueKey('home-illustration-preflight-detail'),
        skipOffstage: false,
      );
      double houseOffset() =>
          tester.widget<Transform>(illustration).transform.entry(1, 3);
      expect(houseOffset(), lessThan(0));
      double progress() => tester
          .widget<FractionallySizedBox>(
            find.byKey(const ValueKey('home-scroll-progress')),
          )
          .widthFactor!;

      expect(progress(), 0);

      position.jumpTo(entry);
      await tester.pump();
      expect(opacity(), offscreenOpacity);
      expect(
        progress(),
        closeTo(position.pixels / position.maxScrollExtent, .001),
      );

      position.jumpTo(entry + 330);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), greaterThan(offscreenOpacity));
      expect(opacity(), lessThan(1));

      await tester.pumpAndSettle();
      expect(opacity(), 1);
      expect(houseOffset(), 0);

      await tester.tap(find.widgetWithText(TextButton, 'CivicOS'));
      await tester.pumpAndSettle();
      expect(position.pixels, 0);
      expect(progress(), 0);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpAndSettle();
      expect(houseOffset(), 0);
    },
  );

  testWidgets('public demo sign-in and partner application work locally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      await tester.pumpWidget(CivicOS(api: DemoApi()));
      await rootBundle.loadString('assets/demo/workspace.json');
      await tester.pump();
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo sign-in'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Continue as demo visitor'));
      await tester.pump();
      await rootBundle.loadString('assets/demo/workspace.json');
    });
    await tester.pumpAndSettle();
    expect(find.text('Workspace tools'), findsOneWidget);
    expect(find.byTooltip('Open navigation'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'My properties'), findsNothing);
    await openWorkspacePage(tester, 'My properties');
    expect(find.textContaining('Riverstone Plot'), findsWidgets);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Demo sign-in'), findsOneWidget);

    await tester.tap(find.text('Become a partner'));
    await tester.pumpAndSettle();
    expect(find.text('Try a sample partner application'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Sample Partner');
    final evidence = find.text('Use sample evidence');
    await tester.ensureVisible(evidence);
    await tester.tap(evidence);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit demo application'));
    await tester.pumpAndSettle();
    expect(find.text('Demo application complete'), findsOneWidget);
  }, skip: !const bool.fromEnvironment('CIVICOS_PUBLIC_PREVIEW'));

  testWidgets('scrolling advances and reverses the walkthrough tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1360, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();

    final heading = find.text('Demo walkthrough', skipOffstage: false);
    final position =
        Scrollable.of(tester.element(heading)).position
            as ScrollPositionWithSingleContext;

    Future<void> wheel(double amount) async {
      position.pointerScroll(amount);
      await tester.pumpAndSettle();
    }

    Semantics tab(String label) => tester.widget<Semantics>(
      find.ancestor(
        of: find.widgetWithText(OutlinedButton, label),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.selected != null,
        ),
      ),
    );
    bool selected(String label) => tab(label).properties.selected!;

    position.jumpTo(tester.getTopLeft(heading).dy);
    await tester.pumpAndSettle();
    expect(selected('Compare records'), isTrue);
    await wheel(180);
    expect(selected('Compare records'), isTrue);
    Future<void> scrollToChapter(String title) async {
      final chapter = find.text(title, skipOffstage: false);
      final tabBottom = tester.getBottomLeft(find.text('Compare records')).dy;
      await wheel(tester.getTopLeft(chapter).dy - tabBottom - 24);
    }

    await scrollToChapter('The setback minimum rises by 1 m');
    expect(selected('Run a preflight'), isTrue);
    await scrollToChapter('Prepare a document handoff');
    expect(selected('Plan a pickup'), isTrue);
    await scrollToChapter('The setback minimum rises by 1 m');
    expect(selected('Run a preflight'), isTrue);
    expect(find.text('Compare records').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Compare records'));
    await tester.pumpAndSettle();
    expect(selected('Compare records'), isTrue);
    await wheel(10);
    expect(selected('Compare records'), isTrue);
  });

  testWidgets('About cards lift as they scroll into view', (tester) async {
    tester.view.physicalSize = const Size(390, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>('/about');
    await tester.pumpAndSettle();

    final card = find.text('Why CivicOS exists', skipOffstage: false);
    final element = tester.element(card);
    final position = Scrollable.of(element).position;
    double lift() => element
        .findAncestorWidgetOfExactType<Transform>()!
        .transform
        .entry(1, 3);

    final entering = lift();
    expect(entering, greaterThan(0));

    position.jumpTo(155);
    await tester.pump();
    expect(lift(), lessThan(entering));
  });

  testWidgets('the public footer follows pricing and opens its pages', (
    tester,
  ) async {
    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();
    final pricing = find.text('Plans and pricing', skipOffstage: false);
    final partners = find.text('Become a CivicOS partner', skipOffstage: false);
    expect(
      tester.getTopLeft(partners).dy,
      greaterThan(tester.getTopLeft(pricing).dy),
    );

    for (final title in [
      'About',
      'Careers',
      'Contact us',
      'Help centre',
      'Privacy',
      'Demo guidelines',
    ]) {
      final link = find.widgetWithText(TextButton, title, skipOffstage: false);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      if (title == 'Help centre') {
        final search = find.widgetWithText(TextField, 'Search help topics');
        await tester.enterText(search, 'preflight');
        await tester.pumpAndSettle();
        expect(find.text('How do I sign in to the demo?'), findsNothing);
        final topic = find.text('Why is a preflight check incomplete?');
        await tester.tap(topic);
        await tester.pumpAndSettle();
        expect(find.textContaining('Open the rule details'), findsOneWidget);
        await tester.enterText(search, 'not an existing topic');
        await tester.pumpAndSettle();
        expect(find.textContaining('No matching topics'), findsOneWidget);
      }
      expect(find.text('Home'), findsNothing);
      await tester.tap(find.widgetWithText(TextButton, 'CivicOS'));
      await tester.pumpAndSettle();
      expect(
        find.text('See what changes for your plot').hitTestable(),
        findsOneWidget,
      );
    }
  });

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
      final target = find.text(text, skipOffstage: false).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(CivicOS(api: DemoApi()));
    await tester.pumpAndSettle();
    expect(find.text('Become a partner'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'How it works'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Pricing'), findsNothing);
    expect(find.text('Sample listings'), findsNothing);
    expect(find.text('Demo plans'), findsNothing);
    final photoCaption = tester.getTopLeft(
      find.text('Illustrative site photo'),
    );
    final diagramCaption = tester.getTopLeft(find.text('Setback diagram'));
    expect(diagramCaption.dx, greaterThan(photoCaption.dx));
    expect(diagramCaption.dy, photoCaption.dy);
    final brandLeft = tester.getTopLeft(find.text('CivicOS').first).dx;
    expect(brandLeft, greaterThan(16));
    expect(
      tester.getTopLeft(find.text('See what changes for your plot')).dx,
      brandLeft,
    );
    final signInRight = tester
        .getTopRight(find.widgetWithText(OutlinedButton, 'Sign in'))
        .dx;
    expect(1440 - signInRight, closeTo(brandLeft, 1));
    expect(
      find.text('Become a CivicOS partner', skipOffstage: false),
      findsOneWidget,
    );
    await tapText('Apply as a partner');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Fictional display name'),
      'Demo Harbor Desk',
    );
    expect(find.text('Previous work or portfolio'), findsNothing);
    await tapText('Captain');
    await tapText('Engineer');
    expect(find.text('Previous work or portfolio'), findsOneWidget);
    await tapText('Submit demo application');
    expect(find.text('Choose sample evidence'), findsNWidgets(3));
    await tapText('Engineer');
    await tapText('Captain');
    await tapText('Submit demo application');
    expect(find.text('Choose sample evidence'), findsNWidgets(2));
    await tapText('Use sample evidence');
    await tapText('Submit demo application');
    final toast = find.textContaining('awaiting review');
    expect(toast, findsOneWidget);
    expect(find.text('Application saved'), findsOneWidget);
    expect(tester.getTopRight(toast).dx, greaterThan(1100));
    expect(tester.getTopRight(toast).dy, lessThan(120));
    await tester.tap(find.byKey(const ValueKey('dismiss-toast')));
    await tester.pumpAndSettle();
    expect(toast, findsNothing);
    await tapText('Sign in');
    await finishDemoSignIn(tester);
    await openWorkspacePage(tester, 'Property partners');
    expect(find.text('Demo Harbor Desk'), findsOneWidget);
    expect(find.textContaining('Awaiting review'), findsOneWidget);
    expect(find.text('Review'), findsNothing);
    expect(find.text('Partner review queue'), findsNothing);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tapText('Demo admin sign-in');
    await tester.enterText(
      find.widgetWithText(TextField, 'Demo email'),
      'demo@civicos.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Demo password'),
      'CivicOS-demo-2026',
    );
    await tapText('Continue to verification');
    expect(find.text('Verify demo sign-in'), findsNothing);
    await finishDemoSignIn(tester, admin: true);
    expect(find.text('Partner review queue'), findsOneWidget);
    await tapText('Review');
    final approve = find.widgetWithText(FilledButton, 'Approve demo provider');
    expect(tester.widget<FilledButton>(approve).onPressed, isNull);
    await tapText('Identity reviewed');
    expect(tester.widget<FilledButton>(approve).onPressed, isNull);
    expect(find.text('Previous work reviewed'), findsNothing);
    await tapText('Service ID reviewed');
    await tapText('Approve demo provider');
    expect(find.textContaining('Verified in demo'), findsOneWidget);
    await tapText('Sign out of admin');
    await tapText('Sign in');
    await finishDemoSignIn(tester);
    await openWorkspacePage(tester, 'Property partners');
    expect(find.text('Demo Harbor Desk'), findsNWidgets(2));
    expect(find.text('Review'), findsNothing);
    await openWorkspacePage(tester, 'Property Concierge');
    await tapText('Asha · Jasmine Records Desk');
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

    await tap(find.text('Guntur'));
    await tap(find.text('Kakinada').last);
    expect(find.text('Kakinada · District guidance'), findsOneWidget);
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
    expect(
      find.text('No verified demo captains are available in this state.'),
      findsOneWidget,
    );
    final request = find.widgetWithText(
      FilledButton,
      'Choose date and save demo request',
    );
    expect(tester.widget<FilledButton>(request).onPressed, isNull);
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
      await openWorkspaceNavigation(tester);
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
      for (final width in [820.0, 375.0, 360.0]) {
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
  testWidgets('dashboard starts full width and navigation opens guide pages', (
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
    expect(find.widgetWithText(ListTile, 'My properties'), findsNothing);
    final fullWidth = tester.getSize(dashboard).width;
    expect(fullWidth, greaterThan(1500));
    await tester.tap(find.widgetWithText(TextButton, 'My properties'));
    await tester.pumpAndSettle();
    await openWorkspaceNavigation(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open navigation'), findsOneWidget);
    expect(tester.getSize(dashboard).width, fullWidth);
    await openWorkspaceNavigation(tester);
    final openWidth = tester.getSize(dashboard).width;
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'My properties'), findsNothing);
    expect(tester.getSize(dashboard).width, greaterThan(1500));
    expect(tester.getSize(dashboard).width, greaterThan(openWidth + 200));
    await openWorkspaceNavigation(tester);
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
    final label = find.widgetWithText(TextFormField, 'Property label');
    await tester.enterText(label, '<b>Demo</b>');
    await tester.ensureVisible(find.text('Save property'));
    await tester.tap(find.text('Save property'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Use plain text without angle brackets'),
      findsOneWidget,
    );
    expect(api.saved, isNull);
    await tester.ensureVisible(label);
    await tester.enterText(label, "O'Brien & Co.");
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
  testWidgets('registration shows saved records and explains the step order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1360, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi()
      ..olderRegistrationApi = true
      ..saved = {
        'id': 'demo',
        'profile': {'name': 'Example plot', 'jurisdiction': 'guntur_demo'},
      }
      ..documentRegister = {
        'documents': [
          {
            'id': 'deed-demo',
            'fields': {
              'registration_reference': 'DEMO-DEED-001',
              'plot_area': '120 yd2',
            },
            'confirmed': ['registration_reference'],
            'review_required': false,
          },
          {
            'id': 'tax-demo',
            'fields': {'plot_area': '120 m2'},
            'confirmed': [],
            'review_required': false,
          },
        ],
        'checks': [
          {'field': 'plot_area', 'conflict': true},
        ],
      };

    await openDemoWorkspace(tester, api);
    await openWorkspacePage(tester, 'Registration');
    final checklist = find.widgetWithText(Card, 'Prepare for registration');
    final register = find.widgetWithText(Card, 'Document register');
    final guide = find.widgetWithText(Card, 'Common property records');
    final deedExample = find.text('Sale deed');
    final certificate = find.text('Encumbrance certificate (EC)');
    expect(
      tester.getRect(guide).top,
      greaterThanOrEqualTo(tester.getRect(register).bottom),
    );
    expect(tester.getSize(guide).width, tester.getSize(checklist).width);
    expect(tester.getSize(guide).width, tester.getSize(register).width);
    expect(
      tester.getTopLeft(deedExample).dy,
      tester.getTopLeft(certificate).dy,
    );
    expect(
      tester.getTopLeft(certificate).dx,
      greaterThan(tester.getTopLeft(deedExample).dx),
    );
    expect(find.text('What to do next'), findsOneWidget);
    expect(find.text('2 saved records'), findsOneWidget);
    expect(find.text('1. Gather records for this property'), findsOneWidget);
    expect(
      find.textContaining('Plot area differs between records'),
      findsOneWidget,
    );
    expect(find.text('Property record 2'), findsOneWidget);

    final deed = find.text('Registration record · DEMO-DEED-001');
    await tester.ensureVisible(deed);
    await tester.tap(deed);
    await tester.pumpAndSettle();
    expect(find.text('120 yd2'), findsOneWidget);
    expect(
      find.textContaining('The land area written in the record'),
      findsOneWidget,
    );
    expect(find.text('Checked against record'), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(deedExample).dx,
      tester.getTopLeft(certificate).dx,
    );
    expect(
      tester.getTopLeft(certificate).dy,
      greaterThan(tester.getTopLeft(deedExample).dy),
    );
    await tester.ensureVisible(certificate);
    await tester.tap(certificate);
    await tester.pumpAndSettle();
    expect(find.textContaining('Summarizes entries found'), findsOneWidget);

    tester.view.physicalSize = const Size(1360, 950);
    await tester.pumpAndSettle();
    final taskSequence = find.widgetWithText(ChoiceChip, 'Task sequence');
    await tester.ensureVisible(taskSequence);
    await tester.tap(taskSequence);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(taskSequence).selected, isTrue);
    expect(find.text('Example plot'), findsOneWidget);
    expect(find.text('What to do first'), findsOneWidget);
    expect(find.text('Check that the records agree'), findsOneWidget);
    expect(find.text('What you can start now'), findsOneWidget);

    await openWorkspacePage(tester, 'Registration');
    expect(find.text('Plot area differs across records'), findsOneWidget);
    expect(find.textContaining('DEMO-DEED-001 · 120 yd2'), findsOneWidget);
    expect(find.text('Property record 2 · 120 m2'), findsOneWidget);
    final prepare = find.text('Prepare a Captain handoff');
    await tester.ensureVisible(prepare);
    await tester.tap(prepare);
    await tester.pumpAndSettle();

    final task = find.widgetWithText(
      CheckboxListTile,
      'Plot area differs across records',
    );
    final copy = find.widgetWithText(FilledButton, 'Copy handoff');
    expect(tester.widget<FilledButton>(copy).onPressed, isNull);
    await tester.ensureVisible(task);
    await tester.tap(task);
    await tester.pumpAndSettle();

    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final copyOne = find.text('Copy handoff (1)');
    await tester.ensureVisible(copyOne);
    await tester.tap(copyOne);
    await tester.pumpAndSettle();
    expect(copied, contains('Plot area differs across records'));
    expect(copied, isNot(contains('DEMO-DEED-001')));

    await openWorkspacePage(tester, 'Registration');
    await tester.ensureVisible(prepare);
    await tester.tap(prepare);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(task).value, isTrue);
  });

  testWidgets('source archives expand into readable text and checksum', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1380, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi()
      ..archives = [
        for (final version in [1, 2])
          {
            'title': 'Synthetic Guntur construction rules',
            'version': version,
            'effective_from': '2026-07-01',
            'checksum': 'archive-checksum-$version',
            'pages': ['front: SYNTHETIC ONLY. Front setback version $version.'],
          },
      ];
    await openDemoWorkspace(tester, api);
    api.unavailablePaths.addAll(['properties', 'sources']);
    await openWorkspacePage(tester, 'Source explorer');
    expect(find.text('Could not load the source archives'), findsOneWidget);
    expect(find.text('Guntur district portal'), findsOneWidget);
    expect(find.textContaining('ClientException'), findsNothing);
    api.unavailablePaths.remove('sources');
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the source archives'), findsNothing);

    for (final version in [1, 2]) {
      final tile = find.text(
        'Synthetic Guntur construction rules · version $version',
      );
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Front setback version $version.'),
        findsOneWidget,
      );
      expect(find.text('archive-checksum-$version'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('housing assistance explains routes before the optional demo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1380, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi();
    await openDemoWorkspace(tester, api);
    await openWorkspacePage(tester, 'Housing assistance');
    expect(find.text('Open official PMAY-U 2.0 portal'), findsOneWidget);
    expect(find.text('Run sample check'), findsNothing);

    Rect goalBounds(String label) =>
        tester.getRect(find.widgetWithText(OutlinedButton, label));
    final build = goalBounds('Build on my land');
    final buy = goalBounds('Find an affordable home');
    final rentDesktop = goalBounds('Find affordable rental housing');
    expect(build.width, buy.width);
    expect(build.top, buy.top);
    expect(build.left, rentDesktop.left);
    expect(build.width, rentDesktop.width);
    expect(rentDesktop.top, greaterThan(build.top));

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    final buildMobile = goalBounds('Build on my land');
    final buyMobile = goalBounds('Find an affordable home');
    expect(buildMobile.left, buyMobile.left);
    expect(buildMobile.width, buyMobile.width);
    expect(buyMobile.top, greaterThan(buildMobile.top));
    final rent = find.text('Find affordable rental housing');
    await tester.ensureVisible(rent);
    await tester.tap(rent);
    await tester.pumpAndSettle();
    expect(find.text('Affordable Rental Housing (ARH)'), findsOneWidget);
    expect(
      find.textContaining('Ask where participating rental projects are listed'),
      findsOneWidget,
    );
    expect(api.benefitRequest, isNull);

    final demo = find.text('Try the fictional demo check');
    await tester.ensureVisible(demo);
    await tester.tap(demo);
    await tester.pumpAndSettle();
    final run = find.text('Run sample check');
    await tester.ensureVisible(run);
    await tester.tap(run);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Does not meet the fictional rule'),
      findsOneWidget,
    );
  });

  testWidgets('rule review explains the change before demo activation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1380, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi()..showRuleChange = true;

    Future<void> click(String label) async {
      final target = find.text(label, skipOffstage: false);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await openDemoWorkspace(tester, api);
    await openWorkspacePage(tester, 'Rule review');
    expect(find.text('At least 2 m'), findsOneWidget);
    expect(find.text('At least 3 m'), findsOneWidget);
    expect(find.textContaining('a 2.5 m front setback'), findsOneWidget);
    await click('Read the archived rule text · Front setback');
    expect(find.textContaining('ge 3 m'), findsOneWidget);

    expect(find.text('Prepare update for review'), findsNothing);
    expect(
      find.text('A demo admin can prepare and activate this update.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await click('Demo admin sign-in');
    await finishDemoSignIn(tester, admin: true);
    await click('Rule review');
    await click('Prepare update for review');
    expect(find.text('Ready to review'), findsOneWidget);
    await click('Activate updated demo rule');
    await tester.enterText(
      find.widgetWithText(TextField, 'Demo reviewer name'),
      'Demo reviewer',
    );
    await tester.pumpAndSettle();
    await click('Activate updated rule');
    expect(api.ruleReviewer, 'Demo reviewer');
    expect(find.text('Updated rule active in the demo'), findsOneWidget);
    expect(
      find.textContaining('Earlier reports still use the original minimum'),
      findsOneWidget,
    );
    await click('See effect on saved properties');
    expect(find.text('Effect on saved demo properties'), findsOneWidget);
  });

  testWidgets('current rules translates the active measurements for readers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1380, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DemoApi()
      ..rules = [
        for (final (id, field, op, value, unit) in [
          ('road', 'road_width', 'ge', '6', 'm'),
          ('height', 'height', 'le', '10', 'm'),
          ('area', 'plot_area', 'ge', '80', 'm2'),
          ('floors', 'floors', 'le', '3', 'count'),
          ('front', 'front', 'ge', '3.5', 'm'),
        ])
          {
            'id': id,
            'assertion': {
              'field': field,
              'op': op,
              'value': value,
              'unit': unit,
            },
            'version': 2,
            'effective_from': '2026-07-01',
            'source': {
              'source_id': 'synthetic-guntur',
              'clause': id,
              'page': 1,
              'excerpt': '$field: $op $value $unit',
            },
          },
      ];
    await openDemoWorkspace(tester, api);
    await openWorkspacePage(tester, 'Current rules');
    for (final summary in [
      'At least 6 m',
      'At most 10 m',
      'At least 80 m²',
      'At most 3 floors',
      'At least 3.5 m',
    ]) {
      expect(find.text(summary), findsOneWidget);
    }
    expect(find.text('road_width: ge 6 m'), findsNothing);
    await tester.tap(find.text('Width of the road beside the plot'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Compare the entered road width with the limit shown above.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Archived rule text'));
    await tester.pumpAndSettle();
    expect(find.text('road_width: ge 6 m'), findsOneWidget);
  });

  testWidgets('preflight shows conflicting plot areas', (tester) async {
    final api = DemoApi()
      ..areaConflict = true
      ..saved = {
        'id': 'demo',
        'profile': {'name': 'Example plot', 'jurisdiction': 'guntur_demo'},
      };
    await openDemoWorkspace(tester, api);
    await tester.ensureVisible(find.text('Preflight report'));
    await tester.tap(find.text('Preflight report'));
    await tester.pumpAndSettle();
    expect(find.text('Property inputs conflict'), findsOneWidget);
    expect(
      find.textContaining(
        'Declared area (85 m²) differs from width × depth (99 m²)',
      ),
      findsOneWidget,
    );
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
    final area = find.byKey(const ValueKey('measurement-value-plot_area'));
    final unit = find.byKey(const ValueKey('measurement-unit-plot_area-yd2'));
    await tester.ensureVisible(area);
    await tester.enterText(area, '-1');
    await tester.pumpAndSettle();
    expect(find.text('Enter a nonnegative number'), findsOneWidget);
    await tester.enterText(area, '100.35');
    await tester.tap(unit);
    await tester.pumpAndSettle();
    await tester.tap(find.text('m²').last);
    await tester.pumpAndSettle();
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
        'value': '100.35',
        'unit': 'm2',
        'provenance': 'user_declared',
      },
      'depth': {'value': '11.15', 'unit': 'm', 'provenance': 'user_confirmed'},
    });
    expect(find.text('Paperwork for an existing property'), findsOneWidget);
    expect(find.text('Document plot'), findsOneWidget);
    expect(find.text('Choose a captain'), findsOneWidget);
    await tester.tap(find.text('Manage property documents'));
    await tester.pumpAndSettle();
    expect(find.text('Add a demo record'), findsOneWidget);
    final trackPaperwork = find.text('Track paperwork with a captain');
    await tester.ensureVisible(trackPaperwork);
    await tester.tap(trackPaperwork);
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
    final plotCard = find.widgetWithText(Card, 'Jasmine Grove Plot');
    final originalSize = tester.getSize(plotCard);
    final search = find.widgetWithText(TextField, 'Search sample properties');
    await tester.enterText(search, 'hyderabad');
    await tester.pumpAndSettle();
    expect(plotCard, findsNothing);
    expect(find.text('Deccan Terrace Flat'), findsOneWidget);
    await tester.tap(find.text('Land'));
    await tester.pumpAndSettle();
    expect(find.text('No matching sample properties'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(plotCard, findsOneWidget);

    await tester.tap(find.text('Land'));
    await tester.pumpAndSettle();
    expect(tester.getSize(plotCard), originalSize);
    await tester.tap(find.text('Jasmine Grove Plot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan this property'));
    await tester.pumpAndSettle();
    expect(find.text('1. Land visit'), findsOneWidget);
    expect(find.text('Sign in to CivicOS'), findsNothing);
  });
}
