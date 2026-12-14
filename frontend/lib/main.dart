import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart' as firebase_core;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, ScrollDirection;
import 'package:http/http.dart' as http;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'journey_storage.dart'
    if (dart.library.js_interop) 'journey_storage_web.dart';

part 'journey_catalog.dart';
part 'input_validation.dart';
part 'housing_assistance.dart';
part 'marketplace.dart';
part 'browser_demo.dart';
part 'google_sign_in.dart';
part 'public_information.dart';
part 'hero_plot.dart';
part 'home_features.dart';
part 'demo_plans.dart';
part 'public_walkthrough.dart';
part 'property_partners.dart';
part 'property_journeys.dart';
part 'property_records.dart';
part 'paperwork_handoff.dart';
part 'rule_review.dart';
part 'workspace_design.dart';
part 'toast.dart';
part 'workspace_guides.dart';

const _publicPreview = bool.fromEnvironment('CIVICOS_PUBLIC_PREVIEW');

void main() => runApp(const CivicOS());

typedef Json = Map<String, dynamic>;

const _workspaceKey = 'civicos.workspace.v1';
const _draftPrefix = 'civicos.property-draft.v1.';

Json _readLocalObject(String key) {
  final value = readJourneyState(key: key);
  if (value == null) return {};
  try {
    return jsonDecode(value) as Json? ?? {};
  } on FormatException {
    return {};
  } on TypeError {
    return {};
  }
}

class CivicApi {
  VoidCallback? onSessionExpired;

  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    final request = http.Request(method, Uri.base.resolve('/api/$path'));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await http.Response.fromStream(await request.send());
    final dynamic data = jsonDecode(response.body);
    if (response.statusCode == 401 && !path.startsWith('session/')) {
      onSessionExpired?.call();
    }
    if (response.statusCode >= 400) {
      final detail = (data as Json)['detail'];
      throw Exception(
        detail is String ? detail : 'Check the submitted fields.',
      );
    }
    return data;
  }
}

const ink = Color(0xff192c24);
const paper = Color(0xfff3f6f2);
const accentGreen = Color(0xff286747);
const line = Color(0xffd8e2d8);
const muted = Color(0xff45594c);
const rust = Color(0xff9b382e);
const successGreen = Color(0xff246347);
const cream = Colors.white;
const sageTint = Color(0xffe8f2e9);
const currentRules = 13;
const governmentProcess = 14;
const tutorial = 15;
const concierge = 16;
const partners = 17;
const browseProperties = 18;

const destinations = <(String, IconData)>[
  ('Dashboard', Icons.space_dashboard_outlined),
  ('My properties', Icons.domain_outlined),
  ('Create property', Icons.add_home_outlined),
  ('Digital twin', Icons.fact_check_outlined),
  ('Construction', Icons.square_foot_outlined),
  ('Documents', Icons.folder_open_outlined),
  ('Registration', Icons.assignment_outlined),
  ('Step order', Icons.account_tree_outlined),
  ('Preflight report', Icons.summarize_outlined),
  ('RegulationDiff', Icons.difference_outlined),
  ('Housing assistance', Icons.volunteer_activism_outlined),
  ('Source explorer', Icons.menu_book_outlined),
  ('Rule review', Icons.rate_review_outlined),
  ('Current rules', Icons.gavel_outlined),
  ('Government process', Icons.account_balance_outlined),
  ('CivicOS tutorial', Icons.school_outlined),
  ('Property Concierge', Icons.support_agent_outlined),
  ('Property partners', Icons.badge_outlined),
  ('Browse properties', Icons.travel_explore_outlined),
];

class CivicOS extends StatelessWidget {
  const CivicOS({super.key, this.api});
  final CivicApi? api;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CivicOS Property & Concierge',
    debugShowCheckedModeBanner: false,
    builder: (context, child) =>
        _ToastHost(child: child ?? const SizedBox.shrink()),
    theme: ThemeData(
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 16, height: 1.45, letterSpacing: 0),
        bodyMedium: TextStyle(fontSize: 15, height: 1.45, letterSpacing: 0),
        bodySmall: TextStyle(fontSize: 13, height: 1.4, letterSpacing: 0),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        labelMedium: TextStyle(fontSize: 13, letterSpacing: 0),
        labelSmall: TextStyle(fontSize: 12, letterSpacing: 0),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: const TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: TextStyle(
          color: ink,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        subtitleTextStyle: TextStyle(color: muted, fontSize: 14, height: 1.4),
      ),
      dividerTheme: const DividerThemeData(color: line),

      colorScheme: ColorScheme.fromSeed(
        seedColor: accentGreen,
        primary: accentGreen,
        secondary: accentGreen,
        tertiary: rust,
        error: rust,
        surface: cream,
      ),
      scaffoldBackgroundColor: paper,
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentGreen,
          minimumSize: const Size(0, 44),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(fontSize: 15, color: muted),
        floatingLabelStyle: const TextStyle(fontSize: 16, color: accentGreen),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        filled: true,
        fillColor: cream,
      ),
    ),
    onGenerateRoute: (settings) {
      for (final page in _PublicPage.values) {
        if (settings.name == page.path) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _PublicInformation(
              page: page,
              home: settings.arguments is VoidCallback
                  ? settings.arguments as VoidCallback
                  : null,
            ),
          );
        }
      }
      return null;
    },
    home: _MarketplaceShell(api: api ?? CivicApi()),
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({
    required this.api,
    required this.registry,
    required this.onSignOut,
    this.listing,
    this.addOwnedProperty = false,
    this.admin = false,
    this.onAdminQueue,
  });
  final CivicApi api;
  final _ProviderRegistry registry;
  final VoidCallback onSignOut;
  final _SampleListing? listing;
  final bool addOwnedProperty;
  final bool admin;
  final VoidCallback? onAdminQueue;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  int section = 0;
  int tutorialStep = 0;
  String? propertyId;
  String? error;
  bool busy = false;
  late bool sidebarOpen;
  bool addingOwned = false;
  List<dynamic> properties = [];
  late Future<dynamic> content;
  final journeyTracker = _JourneyTracker();

  bool get districtPage =>
      section == 0 ||
      section == 10 ||
      section == 11 ||
      section == currentRules ||
      section == governmentProcess ||
      section == concierge;

  Widget locationPicker(
    String label,
    String selection,
    Map<String, String> options,
    String storageKey,
  ) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selection,
        isDense: true,
        isExpanded: true,
        menuWidth: 250,
        items: [
          for (final option in options.entries)
            DropdownMenuItem(
              value: option.key,
              child: Text(option.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) => setState(() {
          journeyTracker.update({storageKey: value!});
          if (section == currentRules || section == 11) content = load();
        }),
      ),
    ),
  );

  CivicApi get api => widget.api;

  @override
  void initState() {
    super.initState();
    final saved = _readLocalObject(_workspaceKey);
    final page = saved['section'];
    if (page is int && page >= 0 && page <= browseProperties) section = page;
    final selected = saved['propertyId'];
    if (selected is String) propertyId = selected;
    addingOwned = section == 2 && saved['addingOwned'] == true;
    if (widget.admin) {
      section = 12;
    } else if (widget.addOwnedProperty) {
      addingOwned = true;
      section = 2;
    } else if (widget.listing case final listing?) {
      section = governmentProcess;
      addingOwned = false;
      selectListing(listing);
    }
    sidebarOpen = section != 0;
    saveWorkspace();
    content = load();
  }

  void saveWorkspace() {
    if (widget.admin) return;
    writeJourneyState(
      jsonEncode({
        'section': section,
        'propertyId': propertyId,
        'addingOwned': addingOwned,
      }),
      key: _workspaceKey,
    );
  }

  void selectListing(_SampleListing listing) {
    journeyTracker.update({
      'state': listing.region.name,
      listing.region == _Region.andhra ? 'district' : 'tg-district':
          listing.district,
      'journey': listing.journey.name,
    });
  }

  void addOwnedProperty() {
    addingOwned = true;
    go(2);
  }

  void openOwnedProperty(String id) {
    journeyTracker.update({
      'journey': _Journey.owned.name,
      'owned-property': id,
    });
    go(concierge);
  }

  Future<dynamic> load() {
    final request = loadDestination();
    // Keep early errors available for FutureBuilder on the next frame.
    request.ignore();
    return request;
  }

  Future<dynamic> loadDestination() async {
    final destination = section;
    if (destination == currentRules) {
      return journeyTracker.isGuntur ? api.call('rules') : null;
    }
    if (destination == 11) {
      if (journeyTracker.region != _Region.andhra) return null;
      return api.call('sources');
    }
    if (destination == tutorial ||
        destination == partners ||
        destination == browseProperties) {
      return null;
    }
    final selected = propertyId;
    final entries = await api.call('properties') as List;
    final selectionExists =
        selected != null && entries.any((entry) => entry['id'] == selected);
    if (mounted && destination == section && selected == propertyId) {
      setState(() {
        properties = entries;
        if (selected != null && !selectionExists) {
          propertyId = null;
          saveWorkspace();
        }
      });
    }
    final id = selectionExists ? selected : null;
    if (destination == 6 && id != null) {
      final registration =
          await api.call('properties/$id/registration') as Json;
      if (registration.containsKey('documents')) return registration;
      final register = await api.call('properties/$id/documents') as Json;
      return {...registration, ...register};
    }
    return switch (destination) {
      9 || 12 => api.call('amendment'),
      4 || 8 when id != null => api.call('properties/$id/report'),
      5 when id != null => api.call('properties/$id/documents'),
      7 when id != null => api.call('properties/$id/registration'),
      _ => null,
    };
  }

  void go(int index) {
    setState(() {
      section = index;
      if (index == 0) sidebarOpen = false;
      if (index != 2) addingOwned = false;
      if (index >= 3 &&
          index <= 8 &&
          propertyId == null &&
          properties.length == 1) {
        propertyId = properties.single['id'] as String;
      }
      saveWorkspace();
      error = null;
      content = load();
    });
  }

  Future<void> mutate(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      if (mounted) setState(() => content = load());
    } catch (exception) {
      if (mounted) setState(() => error = exception.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget navigation(bool drawer) => Material(
    color: ink,
    child: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: IconButton(
                tooltip: 'Close navigation',
                color: Colors.white,
                icon: const Icon(Icons.close, size: 20),
                onPressed: () {
                  if (drawer) {
                    Navigator.pop(context);
                  } else {
                    setState(() => sidebarOpen = false);
                  }
                },
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                for (final index in [
                  0,
                  1,
                  2,
                  browseProperties,
                  for (var index = 3; index < browseProperties; index++) index,
                ]) ...[
                  if (index == 0 ||
                      index == 3 ||
                      index == 9 ||
                      index == governmentProcess)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        12,
                        index == 0 ? 0 : 20,
                        0,
                        6,
                      ),
                      child: Text(
                        switch (index) {
                          0 => 'WORKSPACE',
                          3 => 'PROPERTY TOOLS',
                          governmentProcess => 'GUIDES',
                          _ => 'REGULATIONS',
                        },
                        style: const TextStyle(
                          color: Color(0xffb7cbbd),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ListTile(
                    dense: true,
                    minLeadingWidth: 22,
                    horizontalTitleGap: 9,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    visualDensity: const VisualDensity(vertical: -1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    selected: section == index,
                    selectedTileColor: const Color(0xff325c46),
                    textColor: Colors.white,
                    iconColor: const Color(0xffd0e1d4),
                    selectedColor: Colors.white,
                    leading: Icon(destinations[index].$2, size: 19),
                    title: Text(destinations[index].$1),
                    onTap: busy
                        ? null
                        : () {
                            if (drawer) Navigator.pop(context);
                            go(index);
                          },
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white),
                  title: const Text(
                    'Sign out',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: busy
                      ? null
                      : () {
                          if (drawer) Navigator.pop(context);
                          widget.onSignOut();
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 820;
      final showSidebar = desktop && sidebarOpen;
      final pageWidth = constraints.maxWidth - (showSidebar ? 235 : 0);
      final gutter = (pageWidth * 0.025).clamp(12.0, 32.0);
      final compactLocations = constraints.maxWidth < 520;
      final statePicker = locationPicker('State', journeyTracker.region.name, {
        for (final region in _Region.values) region.name: region.title,
      }, 'state');
      final districtPicker = locationPicker(
        'District',
        journeyTracker.district,
        journeyTracker.region.districts,
        journeyTracker.districtKey,
      );
      return Scaffold(
        appBar: AppBar(
          leading: desktop && !showSidebar
              ? IconButton(
                  tooltip: 'Open navigation',
                  icon: const Icon(Icons.menu),
                  onPressed: () => setState(() => sidebarOpen = true),
                )
              : null,
          titleSpacing: constraints.maxWidth < 430 ? 6 : null,
          title: Text(
            'CivicOS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: constraints.maxWidth < 430 ? 18 : null,
            ),
          ),
          bottom: compactLocations
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(62),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                    child: Row(
                      children: [
                        Expanded(flex: 7, child: statePicker),
                        const SizedBox(width: 8),
                        Expanded(flex: 5, child: districtPicker),
                      ],
                    ),
                  ),
                )
              : null,
          actions: [
            if (widget.onAdminQueue != null)
              IconButton(
                tooltip: 'Partner review queue',
                onPressed: busy ? null : widget.onAdminQueue,
                icon: const Icon(Icons.fact_check_outlined),
              ),
            if (!compactLocations) ...[
              SizedBox(width: 204, child: statePicker),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: (constraints.maxWidth * 0.29).clamp(130.0, 210.0),
                  child: districtPicker,
                ),
              ),
            ],
            if (desktop)
              IconButton(
                tooltip: 'Sign out',
                onPressed: busy ? null : widget.onSignOut,
                icon: const Icon(Icons.logout),
              ),
          ],
        ),
        drawer: desktop ? null : Drawer(child: navigation(true)),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSidebar) SizedBox(width: 235, child: navigation(false)),
            Expanded(
              key: const ValueKey('workspace content'),
              child: SingleChildScrollView(
                key: PageStorageKey(section),
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  desktop ? 24 : 12,
                  gutter,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PageHeading(
                      title: destinations[section].$1,
                      icon: destinations[section].$2,
                      description: switch (section) {
                        0 => 'Open a saved property, start a paperwork checklist, or explore the demo tools.',
                        1 => 'Choose a property to review its profile, documents, and checks.',
                        2 => 'Enter the plot details or use a fictional record to preview suggested values.',
                        3 => 'Review the saved property profile and its measurements.',
                        4 => 'See the space left to build after leaving room along each plot boundary.',
                        5 => 'Compare identifiers and measurements across records for the selected property.',
                        6 => 'See your records and prepare questions for the registration office.',
                        7 => 'See which tasks you can start and what to gather first.',
                        8 => 'Review the fictional rule results, missing facts, and source citations for this proposal.',
                        9 => 'Compare two versions of a demo rule and see which saved properties are affected.',
                        10 => 'Explore official housing support for building, buying or renting in an urban area.',
                        11 => 'Read the fictional rule archives or find district offices and portals that publish official guidance.',
                        12 => 'See what a rule change means and decide when the demo should use it.',
                        currentRules => 'See the rules and versions used in the current demo checks.',
                        governmentProcess => 'Follow the paperwork for your property journey, one step at a time.',
                        concierge => 'Organize missing paperwork and track a simulated pickup and return.',
                        _ => null,
                      },
                      scope: _publicPreview
                          ? 'Browser demo · Fictional data'
                          : districtPage
                          ? '${journeyTracker.districtName} · District guidance'
                          : 'Guntur · Synthetic demonstration',
                    ),
                    const SizedBox(height: 22),
                    if (section >= 3 && section <= 8 && properties.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _PropertyToolbar(
                          section: section,
                          propertyId: propertyId,
                          properties: {
                            for (final item in properties)
                              item['id'] as String:
                                  item['profile']['name'] as String,
                          },
                          busy: busy,
                          selectSection: go,
                          selectProperty: (id) {
                            propertyId = id;
                            go(section);
                          },
                        ),
                      ),
                    if (busy) const LinearProgressIndicator(),
                    if (error != null)
                      _Notice(
                        icon: Icons.error_outline,
                        text: error!.replaceFirst('Exception: ', ''),
                        tone: rust,
                      ),
                    FutureBuilder<dynamic>(
                      future: content,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 36),
                            child: Center(
                              child: CircularProgressIndicator(
                                semanticsLabel: 'Loading workspace',
                              ),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          final sourcePage = section == 11;
                          final failure = panel(
                            sourcePage
                                ? 'Could not load the source archives'
                                : 'Could not load the workspace',
                            [
                              Text(
                                snapshot.error is http.ClientException
                                    ? 'The browser could not reach the local CivicOS server. Try again.'
                                    : 'CivicOS could not load this data. Try again.',
                              ),
                              TextButton(
                                onPressed: () => go(section),
                                child: const Text('Retry'),
                              ),
                            ],
                          );
                          if (!sourcePage) return failure;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              failure,
                              _DistrictSources(
                                journeyTracker.region,
                                journeyTracker.district,
                              ),
                            ],
                          );
                        }
                        return screen(snapshot.data);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget screen(dynamic data) {
    if (section == browseProperties) {
      return _ListingBrowser(
        api: api,
        onSelect: (listing) {
          selectListing(listing);
          go(governmentProcess);
        },
      );
    }
    if (section == partners) {
      return _PartnerDirectory(
        registry: widget.registry,
        region: journeyTracker.region,
      );
    }
    if (section == currentRules) {
      return _CurrentRules(
        data as Json? ?? {},
        journeyTracker.region,
        journeyTracker.district,
      );
    }
    if (section == governmentProcess || section == concierge) {
      return _PropertyJourneyPage(
        key: ValueKey((
          journeyTracker.region,
          journeyTracker.district,
          journeyTracker.journey,
          journeyTracker.ownedProperty,
        )),
        tracker: journeyTracker,
        registry: widget.registry,
        ownedProperties: {
          for (final item in properties)
            item['id'] as String: item['profile']['name'] as String,
        },
        addOwnedProperty: addOwnedProperty,
        openOwnedDocuments: (id) => openProperty(id, 5),
        selectOwnedProperty: (id) =>
            setState(() => journeyTracker.update({'owned-property': id})),
        openDirectory: () => go(partners),
        selectJourney: (journey) =>
            setState(() => journeyTracker.update({'journey': journey.name})),
        change: (changes) => setState(() => journeyTracker.record(changes)),
        concierge: section == concierge,
        openRelatedPage: () =>
            go(section == concierge ? governmentProcess : concierge),
      );
    }
    if (section == tutorial) {
      return _Tutorial(
        index: tutorialStep,
        select: (step) => setState(() => tutorialStep = step),
        go: go,
      );
    }
    if (section == 0) {
      return _Dashboard(
        properties: properties,
        go: go,
        openProperty: openProperty,
        addOwnedProperty: addOwnedProperty,
      );
    }
    if (section == 1) {
      return panel('Saved properties', [
        if (properties.isEmpty)
          const Text('Create a property to start your first preflight.'),
        for (final item in properties)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.domain),
            title: Text(item['profile']['name'] as String),
            subtitle: Text(label(item['profile']['jurisdiction'])),
            trailing: IconButton(
              tooltip: 'Track paperwork',
              icon: const Icon(Icons.support_agent_outlined),
              onPressed: () => openOwnedProperty(item['id'] as String),
            ),
            onTap: () => openProperty(item['id'] as String, 3),
          ),
        TextButton(
          onPressed: addOwnedProperty,
          child: const Text('Add an existing property'),
        ),
      ]);
    }
    if (section == 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (addingOwned)
            const _Notice(
              icon: Icons.upload_file_outlined,
              text: 'Add an existing property using fictional text records or manual details, then choose a captain and track its paperwork.',
            ),
          propertyForm(),
        ],
      );
    }
    if (section >= 3 && section <= 8 && propertyId == null) {
      return panel(
        properties.isEmpty ? 'Create your first property' : 'Choose a property',
        [
          Text(
            properties.isEmpty
                ? 'Add a synthetic property to use this tool.'
                : 'Select a saved property above to open this tool.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => go(properties.isEmpty ? 2 : 1),
            child: Text(
              properties.isEmpty ? 'Create a property' : 'Open my properties',
            ),
          ),
        ],
      );
    }
    final Json values = data as Json? ?? {};
    return switch (section) {
      3 => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: busy ? null : () => openOwnedProperty(propertyId!),
                icon: const Icon(Icons.support_agent_outlined),
                label: const Text('Track paperwork with a captain'),
              ),
            ),
          ),
          propertyForm(
            existing:
                (properties.firstWhere((item) => item['id'] == propertyId)
                        as Json)['profile']
                    as Json,
          ),
        ],
      ),
      4 => construction(values['geometry'] as Json),
      5 => documentScreen(values),
      6 => registration(values),
      7 => dependencyGraph(values),
      8 => report(values),
      9 || 12 => amendment(values),
      10 => _HousingAssistance(api: api, district: journeyTracker.districtName),
      11 => sources(values),
      _ => const SizedBox.shrink(),
    };
  }

  void openProperty(String id, int destination) {
    propertyId = id;
    go(destination);
  }

  Widget propertyForm({Json? existing}) {
    final id = existing == null ? null : propertyId;
    final draftKey = '$_draftPrefix${id ?? 'new'}';
    return PropertyForm(
      key: ValueKey(draftKey),
      draftKey: draftKey,
      existing: existing,
      busy: busy,
      preview: (documents) async => await api.call(
        'properties/document-preview',
        method: 'POST',
        body: {'documents': documents, 'synthetic': true},
      ) as Json,
      save: (body) => mutate(() async {
        final draft = readJourneyState(key: draftKey);
        final item = await api.call(
          id == null ? 'properties' : 'properties/$id',
          method: id == null ? 'POST' : 'PUT',
          body: body,
        ) as Json;
        if (readJourneyState(key: draftKey) == draft) {
          removeJourneyState(key: draftKey);
        }
        if (mounted) {
          propertyId = item['id'] as String;
          if (addingOwned) {
            openOwnedProperty(propertyId!);
          } else {
            go(3);
          }
        }
      }),
    );
  }

  List<Widget> geometryNotes(Json geometry) => [
    if (geometry['preflight_note'] case final String note) Text(note),
    if (geometry['area_discrepancy'] case final Map discrepancy)
      Text(
        'Declared area (${discrepancy['declared_area_m2']} m²) differs from '
        'width × depth (${discrepancy['computed_area_m2']} m²) by more than '
        'the demo tolerance of ${discrepancy['tolerance_m2']} m². Check the plot inputs.',
      ),
  ];

  Widget construction(Json geometry) => panel('Where the building could fit', [
    _StatusTag(switch (geometry['status']) {
      'calculated' => 'Buildable area calculated',
      'no_envelope' => 'Setbacks use the whole plot',
      'unsupported_case' => 'Outside the demo scope',
      _ => 'Measurements needed',
    }),
    ...geometryNotes(geometry),
    if (geometry['status'] == 'calculated') ...[
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: double.infinity,
            height: (constraints.maxWidth * 0.46).clamp(220.0, 480.0),
            child: ColoredBox(
              color: const Color(0xffeff5ee),
              child: InteractiveViewer(
                maxScale: 4,
                child: CustomPaint(painter: PlotPainter(geometry)),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'The dark outline marks the plot. The green area is the space left after setbacks, the gaps you leave along the boundaries. The road-facing side is at the top.',
      ),
      for (final key in [
        'plot_area_m2',
        'envelope_m2',
        'footprint_m2',
        'coverage_percent',
        'floor_area_m2',
      ])
        if (geometry.containsKey(key))
          Text(
            '${const {'plot_area_m2': 'Plot area (m²)', 'envelope_m2': 'Space inside the setbacks (m²)', 'footprint_m2': 'Ground area covered by the building (m²)', 'coverage_percent': 'Plot covered by the building (%)', 'floor_area_m2': 'Total area across all floors (m²)'}[key]} · ${geometry[key]}',
          ),
    ] else if (geometry['missing'] case final List missing)
      Text('Enter ${missing.join(', ')} in the digital twin.')
    else if (geometry['reason'] != null)
      Text(geometry['reason'] as String),
    TextButton(onPressed: () => go(3), child: const Text('Edit plot inputs')),
  ]);

  Widget report(Json values) {
    final results = values['results'] as List;
    return _WorkspaceSplit(
      primary: panel('Rule results', [
        const Text(
          'Each check compares one part of your proposal with a demo rule. Open a check to read the rule text it uses.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          const Text('The property falls outside the supported scenario.'),
        for (final result in results)
          _DetailDisclosure(
            storageId: 'result/${result['rule_id']}',
            title: result['title'] as String,
            icon: result['status'] == 'satisfied'
                ? Icons.check_circle_outline
                : Icons.info_outline,
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusTag(
                    label(result['status']),
                    tone: result['status'] == 'satisfied' ? successGreen : rust,
                  ),
                  Text(result['reason'] as String),
                ],
              ),
            ),
            children: [
              Text(
                '${result['source']['source_id']} · v${result['source']['version']} · page ${result['source']['page']} · ${result['source']['clause']}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(result['source']['excerpt'] as String),
            ],
          ),
      ], icon: Icons.rule_outlined),
      aside: panel('Synthetic preflight · ${values['property']}', [
        _Notice(
          icon: values['overall'] == 'satisfied'
              ? Icons.check_circle_outline
              : Icons.info_outline,
          text: switch (values['overall']) {
            'satisfied' => 'Synthetic checks satisfied',
            'violated' => 'Preflight has blockers',
            'conflicting_rules'
                when values['geometry']['area_discrepancy'] != null =>
              'Property inputs conflict',
            'professional_review_required' => 'Review required',
            'unknown' => 'More information needed',
            _ => label(values['overall']),
          },
          tone: values['overall'] == 'satisfied' ? successGreen : rust,
        ),
        Text(switch (values['overall']) {
          'satisfied' => 'The proposal meets the checks in this fictional rule set. Open each result to see the limit and source.',
          'violated' => 'At least one value falls outside a demo limit. Open the relevant result to see what triggered it.',
          'conflicting_rules' => 'Some checks could not be resolved. Review the geometry notes and the individual rule results.',
          _ => 'Review the checks that need more information and confirm the underlying measurements or records.',
        }, style: const TextStyle(color: muted)),
        const SizedBox(height: 10),
        Text('Demo rules evaluated on ${values['as_of']}'),
        ...geometryNotes(values['geometry'] as Json),
        Wrap(
          children: [
            TextButton(
              onPressed: () => go(4),
              child: const Text('View geometry'),
            ),
            TextButton(
              onPressed: () => go(5),
              child: const Text('Review documents'),
            ),
          ],
        ),
      ], icon: Icons.summarize_outlined),
    );
  }

  Future<void> approve() async {
    final reviewer = await showDialog<String>(
      context: context,
      builder: (_) => const ReviewerDialog(),
    );
    if (reviewer != null && mounted) {
      await mutate(() async {
        await api.call(
          'amendment/approve',
          method: 'POST',
          body: {'reviewer': reviewer},
        );
      });
    }
  }

  Widget sources(Json values) {
    final district = _DistrictSources(
      journeyTracker.region,
      journeyTracker.district,
    );
    if (journeyTracker.region != _Region.andhra) return district;
    return _WorkspaceSplit(
      primary: panel('Synthetic archives', [
        const Text(
          'Read the fictional rule text used in the demo and compare the original version with a sample amendment.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 14),
        for (final archive
            in (values['synthetic_archives'] as List).cast<Json>())
          archiveEntry(archive),
        OutlinedButton.icon(
          onPressed: () => go(9),
          icon: const Icon(Icons.difference_outlined, size: 18),
          label: const Text('Compare versions'),
        ),
      ], icon: Icons.inventory_2_outlined),
      primaryFirst: true,
      aside: district,
      support: panel('Official research sources', [
        for (final source in values['official_research'] as List)
          if (journeyTracker.district == 'guntur' ||
              !(source['title'] as String).startsWith('Guntur'))
            _guideLink(source['title'] as String, source['url'] as String),
      ]),
    );
  }

  Widget archiveEntry(Json archive) {
    final checksum = archive['checksum'] as String;
    final pages = (archive['pages'] as List).cast<String>();
    return _DetailDisclosure(
      storageId: 'archive/$checksum',
      icon: Icons.description_outlined,
      title: '${archive['title']} · version ${archive['version']}',
      subtitle: Text(
        'Effective ${archive['effective_from']} · Fictional rule text',
        style: const TextStyle(color: muted),
      ),
      children: [
        for (final (index, page) in pages.indexed) ...[
          _StatusTag('Page ${index + 1}'),
          for (final rule
              in const LineSplitter()
                  .convert(page)
                  .where((line) => line.trim().isNotEmpty))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                rule,
                style: const TextStyle(color: ink, height: 1.45),
              ),
            ),
        ],
        const Divider(),
        const Text(
          'Archive checksum',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        Text(
          checksum,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 16,
            color: muted,
          ),
        ),
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: checksum));
            if (mounted) _showToast(context, 'Archive checksum copied.');
          },
          icon: const Icon(Icons.copy_outlined, size: 16),
          label: const Text('Copy SHA-256'),
        ),
      ],
    );
  }
}

String label(Object? value) => (value ?? '').toString().replaceAll('_', ' ');

Widget panel(String title, List<Widget> children, {IconData? icon}) => Card(
  margin: const EdgeInsets.only(bottom: 16),
  elevation: 0,
  color: cream,
  clipBehavior: Clip.antiAlias,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: line),
  ),
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              _IconTile(icon, size: 34),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 18,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        ...children,
      ],
    ),
  ),
);

class ReviewerDialog extends StatefulWidget {
  const ReviewerDialog({super.key});

  @override
  State<ReviewerDialog> createState() => _ReviewerDialogState();
}

class _ReviewerDialogState extends State<ReviewerDialog> {
  String reviewer = '';
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const _DialogHeading(
      'Activate the updated demo rule?',
      Icons.rate_review_outlined,
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'CivicOS will use the updated front setback rule for demo reports dated on or after the change date. Enter a name for the local review record.',
        ),
        const SizedBox(height: 14),
        TextField(
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: 'Demo reviewer name',
            errorText: reviewer.isEmpty ? null : _labelError(reviewer),
          ),
          onChanged: (value) => setState(() => reviewer = value),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _labelError(reviewer) == null
            ? () => Navigator.pop(context, reviewer.trim())
            : null,
        child: const Text('Activate updated rule'),
      ),
    ],
  );
}

const inputs = <String, (String, String)>{
  'plot_area': ('Declared plot area', 'yd2'),
  'width': ('Plot width', 'm'),
  'depth': ('Plot depth', 'm'),
  'road_width': ('Adjacent road width', 'm'),
  'front': ('Front setback', 'm'),
  'rear': ('Rear setback', 'm'),
  'left': ('Left setback', 'm'),
  'right': ('Right setback', 'm'),
  'height': ('Building height', 'm'),
  'floors': ('Floors', 'count'),
  'footprint': ('Proposed footprint area', 'm2'),
  'floor_area': ('Proposed total floor area', 'm2'),
};

class PropertyForm extends StatefulWidget {
  const PropertyForm({
    super.key,
    this.existing,
    required this.draftKey,
    required this.busy,
    required this.save,
    required this.preview,
  });
  final Json? existing;
  final String draftKey;
  final bool busy;
  final ValueChanged<Json> save;
  final Future<Json> Function(List<String>) preview;

  @override
  State<PropertyForm> createState() => _PropertyFormState();
}

class _PropertyFormState extends State<PropertyForm> {
  final form = GlobalKey<FormState>();
  final reviewForm = GlobalKey<FormState>();
  late final TextEditingController name;
  late final Map<String, TextEditingController> values;
  late bool jurisdiction, irregular, residential, prior, pending;
  late bool showForm;
  bool reading = false;
  Json? suggestions;
  String? previewError;
  final imported = <String, Json>{};
  final selectedUnits = <String, String>{};

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    name = TextEditingController(text: existing?['name'] as String? ?? '');
    showForm = existing != null;
    jurisdiction = existing?['jurisdiction'] == 'guntur_demo';
    irregular = existing?['shape'] == 'irregular';
    residential = existing?['category'] != 'other';
    prior = existing?['existing_approval'] == true;
    pending = existing?['pending_application'] == true;
    values = {
      for (final key in inputs.keys)
        key: TextEditingController(
          text: existing?['facts']?[key]?['value']?.toString() ?? '',
        ),
    };
    restoreDraft();
  }

  void restoreDraft() {
    final draft = _readLocalObject(widget.draftKey);
    if (draft['review'] case final Json review) {
      if (review['facts'] is Json && review['warnings'] is Json) {
        loadSuggestions(review);
      }
    }
    if (draft['name'] case final String value) name.text = value;
    if (draft['values'] case final Json fields) {
      for (final key in inputs.keys) {
        if (fields[key] case final String value) values[key]!.text = value;
      }
    }
    if (draft['units'] case final Json units) {
      for (final key in inputs.keys) {
        if (units[key] case final String unit) selectedUnits[key] = unit;
      }
    }
    showForm = widget.existing != null || draft['showForm'] == true;
    jurisdiction = _draftFlag(draft, 'jurisdiction', jurisdiction);
    irregular = _draftFlag(draft, 'irregular', irregular);
    residential = _draftFlag(draft, 'residential', residential);
    prior = _draftFlag(draft, 'prior', prior);
    pending = _draftFlag(draft, 'pending', pending);
  }

  bool _draftFlag(Json draft, String key, bool fallback) =>
      draft[key] is bool ? draft[key] as bool : fallback;

  void saveDraft() => writeJourneyState(
    jsonEncode({
      'name': name.text,
      'values': {
        for (final entry in values.entries) entry.key: entry.value.text,
      },
      'units': selectedUnits,
      'showForm': showForm,
      'jurisdiction': jurisdiction,
      'irregular': irregular,
      'residential': residential,
      'prior': prior,
      'pending': pending,
      'review': suggestions,
    }),
    key: widget.draftKey,
  );

  void updateDraft(VoidCallback change) {
    setState(change);
    saveDraft();
  }

  @override
  void dispose() {
    name.dispose();
    for (final controller in values.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void fillExample() {
    name.text = 'Illustrative Guntur plot';
    const example = [
      '120',
      '9',
      '11.15',
      '6',
      '2.5',
      '1',
      '1',
      '1',
      '9',
      '2',
      '42',
      '84',
    ];
    imported.clear();
    selectedUnits.clear();
    for (final (index, key) in inputs.keys.indexed) {
      values[key]!.text = example[index];
    }
    updateDraft(() {
      jurisdiction = true;
      showForm = true;
    });
  }

  Future<void> previewDocuments({bool example = false}) async {
    setState(() {
      reading = true;
      previewError = null;
    });
    try {
      final documents = <String>[];
      if (example) {
        documents.add(
          'property_reference: Example residential plot\n'
          'plot_area: 120 yd2\nwidth: 9 m\ndepth: 11.15 m',
        );
      } else {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['txt'],
        );
        if (files.isEmpty) return;
        if (files.length > 3) {
          throw const FormatException('Choose up to three files.');
        }
        var bytesRead = 0;
        for (final file in files) {
          final size = await file.length();
          if (size == null || size > 100000) {
            throw const FormatException('Choose text files under 100 KB each.');
          }
          final bytes = await file.readAsBytes();
          bytesRead += bytes.length;
          if (bytes.length > 100000 || bytesRead > 300000) {
            throw const FormatException('Choose text files under 100 KB each.');
          }
          documents.add(_validatedDocumentText(bytes));
        }
      }
      final result = await widget.preview(documents);
      if (mounted) {
        updateDraft(() => loadSuggestions(result));
        if (MediaQuery.sizeOf(context).width < 760) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final review = reviewForm.currentContext;
            if (review != null) {
              Scrollable.ensureVisible(
                review,
                alignment: 0.05,
                duration: MediaQuery.disableAnimationsOf(review)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
              );
            }
          });
        }
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => previewError = error is FormatException ? error.message : 'We could not preview these files. Check the format or enter details manually.',
        );
      }
    } finally {
      if (mounted) setState(() => reading = false);
    }
  }

  void loadSuggestions(Json preview) {
    final title = preview['name'];
    name.text = title is String ? title : '';
    imported.clear();
    selectedUnits.clear();
    final facts = preview['facts'] as Json;
    for (final key in inputs.keys) {
      values[key]!.clear();
      if (facts[key] case {
        'value': final String value,
        'unit': final String unit,
      }) {
        values[key]!.text = value;
        imported[key] = {'value': value, 'unit': unit};
        selectedUnits[key] = unit;
      }
    }
    final warnings = preview['warnings'] as Json;
    suggestions = {
      'name': title is String ? title : null,
      'facts': Map.of(imported),
      'warnings': {
        for (final entry in warnings.entries)
          if (entry.value is String) entry.key: entry.value,
      },
    };
  }

  String fieldUnit(String key) =>
      selectedUnits[key] ??
      (widget.existing?['facts']?[key]?['unit'] as String?) ??
      inputs[key]!.$2;

  bool matchesFact(Json? fact, String value, String unit) =>
      fact != null && fact['value'].toString() == value && fact['unit'] == unit;

  Json savedFact(String key) {
    final value = values[key]!.text.trim();
    final unit = fieldUnit(key);
    final prior = widget.existing?['facts']?[key] as Json?;
    var provenance = 'user_declared';
    if (matchesFact(imported[key], value, unit)) {
      provenance = 'user_confirmed';
    } else if (matchesFact(prior, value, unit)) {
      provenance = prior?['provenance'] as String? ?? 'user_declared';
    }
    return {'value': value, 'unit': unit, 'provenance': provenance};
  }

  String? validateMeasurement(String key, String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final amount = text.trim();
    final number = amount.length <= 64 && _measurementSyntax.hasMatch(amount)
        ? double.tryParse(amount)
        : null;
    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a nonnegative number';
    }
    if (number > 1000000000) return 'Enter a smaller number';
    final mantissa = amount.toLowerCase().split('e').first;
    if ((number == 0 && RegExp(r'[1-9]').hasMatch(mantissa)) ||
        (number > 0 && number < 1e-12)) {
      return 'Enter a larger number';
    }
    if (key == 'floors' && number != number.truncate()) {
      return 'Enter a whole number';
    }
    return null;
  }

  Widget measurementField(String key, {bool review = false}) {
    final unit = fieldUnit(key);
    final label = inputs[key]!.$1;
    final units = switch (inputs[key]!.$2) {
      'm' => ['m', 'ft'],
      'm2' || 'yd2' => ['m2', 'yd2'],
      _ => ['count'],
    };
    if (!units.contains(unit)) units.add(unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                label: label,
                child: TextFormField(
                  key: ValueKey('measurement-value-$key'),
                  controller: values[key],
                  enabled: !reading,
                  decoration: const InputDecoration(hintText: 'Value'),
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: key != 'floors',
                  ),
                  validator: (text) => validateMeasurement(key, text),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (_) {
                    if (!review && imported.containsKey(key)) setState(() {});
                    saveDraft();
                  },
                ),
              ),
            ),
            if (units.length > 1) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 84,
                child: Semantics(
                  label: '$label unit',
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('measurement-unit-$key-$unit'),
                    initialValue: unit,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      for (final option in units)
                        DropdownMenuItem(
                          value: option,
                          child: Text(displayUnit(option)),
                        ),
                    ],
                    onChanged: reading
                        ? null
                        : (option) {
                            if (option != null) {
                              updateDraft(() => selectedUnits[key] = option);
                            }
                          },
                  ),
                ),
              ),
            ],
          ],
        ),
        if (!review &&
            matchesFact(imported[key], values[key]!.text.trim(), unit))
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'From document',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget importStep() {
    final preview = suggestions;
    final facts = preview?['facts'] as Json? ?? {};
    final warnings = preview?['warnings'] as Json? ?? {};
    final title = preview?['name'] as String?;
    final upload = panel('Start with your documents', [
      const _IconTile(Icons.upload_file_outlined),
      const SizedBox(height: 12),
      const Text(
        'Upload up to three synthetic .txt files with labeled fields, such as plot_area: 120 yd2. Review the extracted details before saving.',
        style: TextStyle(color: muted, height: 1.45),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: reading ? null : () => previewDocuments(),
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(
              preview == null ? 'Upload documents' : 'Choose other documents',
            ),
          ),
          OutlinedButton(
            onPressed: reading ? null : () => previewDocuments(example: true),
            child: const Text('Try a sample document'),
          ),
        ],
      ),
      if (reading)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: LinearProgressIndicator(semanticsLabel: 'Reading documents'),
        ),
      if (previewError case final String message)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: _Notice(icon: Icons.error_outline, text: message, tone: rust),
        ),
    ]);
    final review = preview == null
        ? null
        : Form(
            key: reviewForm,
            child: panel('Review suggested details', [
              if (title == null && facts.isEmpty)
                const Text(
                  'No supported values were found. You can enter your details manually.',
                )
              else ...[
                const Text(
                  'Check the values and choose the units shown in your records. Changing a unit keeps the number you entered.',
                  style: TextStyle(color: muted, height: 1.4),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: name,
                  onChanged: (_) => saveDraft(),
                  enabled: !reading,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Property label',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? null
                      : _labelError(value),
                ),
                for (final key in facts.keys)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: measurementField(key, review: true),
                  ),
              ],
              for (final warning in warnings.entries)
                _Notice(
                  icon: Icons.info_outline,
                  text:
                      '${inputs[warning.key]?.$1 ?? 'Property label'} · ${warning.value}',
                  tone: rust,
                ),
              if (title != null || facts.isNotEmpty) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: reading
                      ? null
                      : () {
                          if (reviewForm.currentState!.validate()) {
                            updateDraft(() => showForm = true);
                          }
                        },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Use these details'),
                ),
              ],
            ]),
          );
    final manual = panel('Other ways to start', [
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: reading
                ? null
                : () => updateDraft(() => showForm = true),
            child: const Text('Enter details manually'),
          ),
          TextButton(
            onPressed: reading ? null : fillExample,
            child: const Text('Fill the 120 sq yd example'),
          ),
        ],
      ),
    ]);
    if (review == null) {
      return _ResponsiveGrid(minColumnWidth: 400, children: [upload, manual]);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              upload,
              const SizedBox(height: gap),
              review,
              const SizedBox(height: gap),
              manual,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  upload,
                  const SizedBox(height: gap),
                  manual,
                ],
              ),
            ),
            const SizedBox(width: gap),
            Expanded(flex: 3, child: review),
          ],
        );
      },
    );
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    widget.save({
      'name': name.text.trim(),
      'jurisdiction': jurisdiction ? 'guntur_demo' : 'unconfirmed',
      'shape': irregular ? 'irregular' : 'rectangle',
      'category': residential ? 'residential' : 'other',
      'existing_approval': prior,
      'pending_application': pending,
      'special_cases': widget.existing?['special_cases'] ?? [],
      'facts': {
        for (final entry in inputs.entries)
          if (values[entry.key]!.text.trim().isNotEmpty)
            entry.key: savedFact(entry.key),
      },
    });
  }

  Widget dimensions(String title, List<String> fields) => panel(title, [
    LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = ((constraints.maxWidth + gap) / (205 + gap))
            .floor()
            .clamp(1, 2);
        final fieldWidth =
            (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final key in fields)
              SizedBox(width: fieldWidth, child: measurementField(key)),
          ],
        );
      },
    ),
  ]);

  List<Widget> measurementSections() => [
    dimensions('Plot dimensions', [
      'plot_area',
      'width',
      'depth',
      'road_width',
    ]),
    dimensions('Proposed setbacks', ['front', 'rear', 'left', 'right']),
    dimensions('Building proposal', [
      'height',
      'floors',
      'footprint',
      'floor_area',
    ]),
  ];

  String displayUnit(String unit) => switch (unit) {
    'm2' => 'm²',
    'yd2' => 'yd²',
    'count' => '',
    _ => unit,
  };

  @override
  Widget build(BuildContext context) => !showForm
      ? importStep()
      : Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.existing == null && imported.isNotEmpty)
                const _Notice(
                  icon: Icons.check_circle_outline,
                  text: 'Document details added. You can edit them or save now and complete the proposal later.',
                ),
              if (showForm &&
                  (suggestions?['warnings'] as Json? ?? {}).isNotEmpty)
                const _Notice(
                  icon: Icons.info_outline,
                  text: 'Values that needed review were left blank.',
                  tone: rust,
                ),
              panel('Property details', [
                TextFormField(
                  controller: name,
                  onChanged: (_) => saveDraft(),
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Property label',
                  ),
                  validator: (value) => _labelError(value),
                ),
                const SizedBox(height: 8),
                _ResponsiveGrid(
                  minColumnWidth: 235,
                  gap: 10,
                  children: [
                    for (final (title, detail, checked, toggle) in [
                      (
                        'Use the synthetic Guntur jurisdiction',
                        'Run the fictional Guntur checks.',
                        jurisdiction,
                        (bool value) => updateDraft(() => jurisdiction = value),
                      ),
                      (
                        'Residential property',
                        'The demo checks individual residential plots.',
                        residential,
                        (bool value) => updateDraft(() => residential = value),
                      ),
                      (
                        'Irregular plot',
                        'Flag a plot that needs a separate review.',
                        irregular,
                        (bool value) => updateDraft(() => irregular = value),
                      ),
                    ])
                      Material(
                        color: checked ? sageTint : paper,
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(color: line),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: checked,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(title),
                          subtitle: Text(detail),
                          onChanged: (value) => toggle(value ?? false),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ExpansionTile(
                  key: const PageStorageKey('property-approval-history'),
                  initiallyExpanded: prior || pending,
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Approval history'),
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: prior,
                      title: const Text('Existing approval'),
                      onChanged: (value) => updateDraft(() => prior = value!),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: pending,
                      title: const Text('Pending application'),
                      onChanged: (value) => updateDraft(() => pending = value!),
                    ),
                  ],
                ),
              ]),
              if (widget.existing == null)
                panel('Measurements and proposal', [
                  ExpansionTile(
                    key: const PageStorageKey('property-measurements'),
                    initiallyExpanded: imported.isNotEmpty,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    maintainState: true,
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Review or add measurements'),
                    subtitle: const Text('Optional when you first save'),
                    children: [
                      _ResponsiveGrid(
                        minColumnWidth: 340,
                        children: measurementSections(),
                      ),
                    ],
                  ),
                ])
              else
                _ResponsiveGrid(
                  minColumnWidth: 340,
                  children: measurementSections(),
                ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: sageTint,
                  border: Border.all(color: line),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    const Text(
                      'Blank entries stay unknown. You can add missing details later.',
                      style: TextStyle(color: muted),
                    ),
                    FilledButton.icon(
                      onPressed: widget.busy ? null : submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Save property'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
}

class PlotPainter extends CustomPainter {
  const PlotPainter(this.geometry);
  final Json geometry;

  @override
  void paint(Canvas canvas, Size size) {
    double number(String key) => double.parse(geometry[key].toString());
    final width = number('plot_width_m');
    final depth = number('plot_depth_m');
    final scale = math.min(
      (size.width - 24) / width,
      (size.height - 24) / depth,
    );
    if (!scale.isFinite || scale <= 0) return;
    final plot = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: width * scale,
      height: depth * scale,
    );
    final envelope = Rect.fromLTWH(
      plot.left + number('left_m') * scale,
      plot.top + number('front_m') * scale,
      number('envelope_width_m') * scale,
      number('envelope_depth_m') * scale,
    );
    canvas.drawRect(plot, Paint()..color = paper);
    canvas.drawRect(envelope, Paint()..color = const Color(0xffb4d6b6));
    canvas.drawRect(
      plot,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(PlotPainter oldDelegate) =>
      geometry != oldDelegate.geometry;
}
