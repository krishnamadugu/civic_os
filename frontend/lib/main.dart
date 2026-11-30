import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'journey_storage.dart'
    if (dart.library.js_interop) 'journey_storage_web.dart';

part 'journey_catalog.dart';
part 'marketplace.dart';
part 'property_partners.dart';
part 'property_journeys.dart';
part 'workspace_design.dart';
part 'workspace_guides.dart';

void main() => runApp(const CivicOS());

typedef Json = Map<String, dynamic>;

class CivicApi {
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    final request = http.Request(method, Uri.base.resolve('/api/$path'));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await http.Response.fromStream(await request.send());
    final dynamic data = jsonDecode(response.body);
    if (response.statusCode >= 400) {
      final detail = (data as Json)['detail'];
      throw Exception(
        detail is String ? detail : 'Check the submitted fields.',
      );
    }
    return data;
  }
}

const ink = Color(0xff142f32);
const paper = Color(0xfff4f6f5);
const teal = Color(0xff155e54);
const line = Color(0xffdce5e2);
const muted = Color(0xff4c6462);
const rust = Color(0xff8d422e);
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
  ('Dependencies', Icons.account_tree_outlined),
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
    theme: ThemeData(
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: const TextStyle(
          color: ink,
          fontSize: 23,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: TextStyle(
          color: ink,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        subtitleTextStyle: TextStyle(color: muted, fontSize: 13, height: 1.35),
      ),
      dividerTheme: const DividerThemeData(color: line),

      colorScheme: ColorScheme.fromSeed(seedColor: teal, surface: Colors.white),
      scaffoldBackgroundColor: paper,
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        filled: true,
        fillColor: const Color(0xfff8faf9),
      ),
    ),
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
  });
  final CivicApi api;
  final _ProviderRegistry registry;
  final VoidCallback onSignOut;
  final _SampleListing? listing;
  final bool addOwnedProperty;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  int section = 0;
  int tutorialStep = 0;
  String? propertyId;
  String? error;
  bool busy = false;
  bool sidebarOpen = true;
  bool addingOwned = false;
  List<dynamic> properties = [];
  late Future<dynamic> content;
  final journeyTracker = _JourneyTracker();

  bool get districtPage =>
      section == 0 ||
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
    if (widget.addOwnedProperty) {
      addingOwned = true;
      section = 2;
    } else if (widget.listing case final listing?) {
      section = governmentProcess;
      selectListing(listing);
    }
    content = load();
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

  Future<dynamic> load() async {
    final destination = section;
    if (destination == currentRules) {
      return journeyTracker.isGuntur ? api.call('rules') : null;
    }
    if ((destination == 11 && journeyTracker.region == _Region.telangana) ||
        destination == tutorial ||
        destination == partners ||
        destination == browseProperties) {
      return null;
    }
    final selected = propertyId;
    final entries = await api.call('properties') as List;
    if (mounted && destination == section && selected == propertyId) {
      setState(() => properties = entries);
    }
    return switch (destination) {
      9 || 12 => api.call('amendment'),
      11 => api.call('sources'),
      4 || 8 when selected != null => api.call('properties/$selected/report'),
      5 when selected != null => api.call('properties/$selected/documents'),
      6 ||
      7 when selected != null => api.call('properties/$selected/registration'),
      _ => null,
    };
  }

  void go(int index) {
    setState(() {
      section = index;
      if (index != 2) addingOwned = false;
      if (index >= 3 &&
          index <= 8 &&
          propertyId == null &&
          properties.length == 1) {
        propertyId = properties.single['id'] as String;
      }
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
                          color: Color(0xffa4c4bd),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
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
                    selectedTileColor: const Color(0xff2c514e),
                    textColor: Colors.white,
                    iconColor: const Color(0xffc6ddd2),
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
          actions: [
            SizedBox(
              width: (constraints.maxWidth * 0.25).clamp(76.0, 174.0),
              child: locationPicker('State', journeyTracker.region.name, {
                for (final region in _Region.values) region.name: region.title,
              }, 'state'),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                width: (constraints.maxWidth * 0.29).clamp(80.0, 210.0),
                child: locationPicker(
                  'District',
                  journeyTracker.district,
                  journeyTracker.region.districts,
                  journeyTracker.districtKey,
                ),
              ),
            ),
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
                      scope: districtPage
                          ? '${journeyTracker.districtName} · District guidance'
                          : 'Guntur · Synthetic demonstration',
                    ),
                    const SizedBox(height: 22),
                    if (section >= 3 && section <= 8 && properties.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(propertyId),
                          initialValue: propertyId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Selected property',
                          ),
                          items: [
                            for (final item in properties)
                              DropdownMenuItem<String>(
                                value: item['id'] as String,
                                child: Text(
                                  item['profile']['name'] as String,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: busy
                              ? null
                              : (id) {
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
                          return panel('Could not load the workspace', [
                            Text(snapshot.error.toString()),
                            TextButton(
                              onPressed: () => go(section),
                              child: const Text('Retry'),
                            ),
                          ]);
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
              text:
                  'Add an existing property using fictional text records or manual details, then choose a captain and track its paperwork.',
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
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => openOwnedProperty(propertyId!),
                  icon: const Icon(Icons.support_agent_outlined),
                  label: const Text('Track paperwork with a captain'),
                ),
                OutlinedButton.icon(
                  onPressed: () => go(8),
                  icon: const Icon(Icons.summarize_outlined),
                  label: const Text('Open preflight'),
                ),
                OutlinedButton.icon(
                  onPressed: () => go(4),
                  icon: const Icon(Icons.square_foot_outlined),
                  label: const Text('View envelope'),
                ),
                OutlinedButton.icon(
                  onPressed: () => go(5),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Review documents'),
                ),
              ],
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
      10 => BenefitScreen(api: api),
      11 => sources(values),
      _ => const SizedBox.shrink(),
    };
  }

  void openProperty(String id, int destination) {
    propertyId = id;
    go(destination);
  }

  Widget propertyForm({Json? existing}) => PropertyForm(
    key: ValueKey(propertyId ?? 'new'),
    existing: existing,
    busy: busy,
    preview: (documents) async =>
        await api.call(
              'properties/document-preview',
              method: 'POST',
              body: {'documents': documents, 'synthetic': true},
            )
            as Json,
    save: (body) => mutate(() async {
      final item =
          await api.call(
                existing == null ? 'properties' : 'properties/$propertyId',
                method: existing == null ? 'POST' : 'PUT',
                body: body,
              )
              as Json;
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

  Widget construction(Json geometry) => panel('Rectangular plot geometry', [
    Text(label(geometry['status'])),
    if (geometry['preflight_note'] case final String note) Text(note),
    if (geometry['status'] == 'calculated') ...[
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: double.infinity,
            height: (constraints.maxWidth * 0.46).clamp(220.0, 480.0),
            child: ColoredBox(
              color: const Color(0xffedf4f1),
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
        'Dark outline: plot. Green area: envelope within the proposed setbacks. Frontage is along the top edge.',
      ),
      for (final key in [
        'plot_area_m2',
        'envelope_m2',
        'footprint_m2',
        'coverage_percent',
        'floor_area_m2',
      ])
        if (geometry.containsKey(key)) Text('${label(key)} · ${geometry[key]}'),
    ] else if (geometry['missing'] case final List missing)
      Text('Enter ${missing.join(', ')} in the digital twin.')
    else if (geometry['reason'] != null)
      Text(geometry['reason'] as String),
    TextButton(onPressed: () => go(3), child: const Text('Edit plot inputs')),
  ]);

  Widget documentScreen(Json values) => panel('Synthetic property records', [
    const Text(
      'Upload UTF-8 text with one field per line, such as plot_area: 120 yd2 or survey_number: DEMO-12.',
    ),
    TextButton(
      onPressed: busy ? null : () => openOwnedProperty(propertyId!),
      child: const Text('Track paperwork with a captain'),
    ),
    TextButton.icon(
      icon: const Icon(Icons.upload_file),
      label: const Text('Upload synthetic text'),
      onPressed: busy
          ? null
          : () => mutate(() async {
              final file = await FilePicker.pickFile(
                type: FileType.custom,
                allowedExtensions: ['txt'],
              );
              if (file == null) return;
              final size = await file.length();
              if (size == null || size > 256000) {
                throw Exception('Text files must be 256 KB or smaller.');
              }
              final bytes = await file.readAsBytes();
              await api.call(
                'properties/$propertyId/documents',
                method: 'POST',
                body: {'text': utf8.decode(bytes), 'synthetic': true},
              );
            }),
    ),
    for (final doc in values['documents'] as List)
      _DetailDisclosure(
        storageId: 'record/${doc['id']}',
        icon: Icons.description_outlined,
        title: 'Record ${(doc['id'] as String).substring(0, 8)}',
        children: [
          for (final entry in (doc['fields'] as Json).entries)
            ListTile(
              title: Text('${label(entry.key)} · ${entry.value}'),
              trailing: (doc['confirmed'] as List).contains(entry.key)
                  ? const _StatusTag('Confirmed')
                  : TextButton(
                      onPressed: busy
                          ? null
                          : () => mutate(() async {
                              await api.call(
                                'properties/$propertyId/documents/${doc['id']}/confirm',
                                method: 'POST',
                                body: {'field': entry.key},
                              );
                            }),
                      child: const Text('Confirm'),
                    ),
            ),
          TextButton(
            onPressed: busy
                ? null
                : () => mutate(() async {
                    await api.call(
                      'properties/$propertyId/documents/${doc['id']}',
                      method: 'DELETE',
                    );
                  }),
            child: const Text('Delete synthetic record'),
          ),
        ],
      ),
    for (final check in values['checks'] as List)
      if (check['conflict'] == true ||
          (check['missing_or_unusable'] as List).isNotEmpty)
        Text(
          '${label(check['field'])} · ${check['conflict'] == true ? 'Conflicting values' : 'Missing or unusable values'}',
        ),
  ]);

  Widget dependencyGraph(Json values) {
    final graph = values['graph'] as Json;
    final steps = {
      for (final step in values['steps'] as List) step['id']: step,
    };
    return panel('Suggested dependency graph', [
      const Text(
        'Arrows show suggested order. Each step can be tracked independently.',
      ),
      const SizedBox(height: 12),
      for (final edge in graph['edges'] as List)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(steps[edge['from']]['title'] as String)),
            const Padding(
              padding: EdgeInsets.only(left: 18, top: 4, bottom: 4),
              child: Icon(
                Icons.arrow_downward,
                semanticLabel: 'Suggested next step',
              ),
            ),
            Chip(label: Text(steps[edge['to']]['title'] as String)),
          ],
        ),
      const SizedBox(height: 12),
      for (final step in steps.values)
        if (step['suggested_next'] == true)
          ListTile(
            leading: const Icon(Icons.arrow_forward),
            title: Text(step['title'] as String),
            subtitle: const Text('Available next action'),
          ),
      TextButton(
        onPressed: () => go(6),
        child: const Text('Track registration steps'),
      ),
    ]);
  }

  Widget registration(Json values) => panel(
    section == 6
        ? 'Suggested transaction checklist'
        : 'Suggested prerequisites',
    [
      const Text(
        'The demo tracks suggested steps. Confirm statutory documents and charges directly with the registrar.',
      ),
      for (final step in values['steps'] as List)
        ListTile(
          leading: Icon(
            step['complete'] == true
                ? Icons.check_circle_outline
                : Icons.circle_outlined,
          ),
          title: Text(step['title'] as String),
          subtitle: Text(
            (step['suggested_dependencies'] as List).isEmpty
                ? 'No suggested prerequisite'
                : 'After: ${(step['suggested_dependencies'] as List).map((id) => (values['steps'] as List).firstWhere((item) => item['id'] == id)['title']).join(', ')}',
          ),
          trailing: section == 6 && step['complete'] == false
              ? TextButton(
                  onPressed: busy
                      ? null
                      : () => mutate(() async {
                          await api.call(
                            'properties/$propertyId/registration/${step['id']}',
                            method: 'POST',
                          );
                        }),
                  child: const Text('Complete'),
                )
              : null,
        ),
      TextButton(
        onPressed: () =>
            launchUrl(Uri.parse(values['authority_url'] as String)),
        child: const Text('Open Guntur District Registrar'),
      ),
    ],
  );

  Widget report(Json values) {
    final results = values['results'] as List;
    return _WorkspaceSplit(
      primary: panel('Rule results', [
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
                    tone: result['status'] == 'satisfied' ? teal : rust,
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
      aside: panel(
        'Synthetic preflight · ${values['property']}',
        [
          _Notice(
            icon: values['overall'] == 'satisfied'
                ? Icons.check_circle_outline
                : Icons.info_outline,
            text: switch (values['overall']) {
              'satisfied' => 'Synthetic checks satisfied',
              'violated' => 'Preflight has blockers',
              'professional_review_required' => 'Review required',
              'unknown' => 'More information needed',
              _ => label(values['overall']),
            },
            tone: values['overall'] == 'satisfied' ? teal : rust,
          ),
          Text('Fixture evaluation date · ${values['as_of']}'),
          if (values['geometry']['preflight_note'] case final String note)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(note)),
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
        ],
        icon: Icons.summarize_outlined,
      ),
    );
  }

  Widget amendment(Json values) => panel('Synthetic front-setback amendment', [
    Text('Fixture effective date · ${values['effective_from']}'),
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: _StatusTag(
        values['approval'] != null
            ? 'Approved for synthetic execution'
            : values['candidate'] != null
            ? 'Awaiting demo review'
            : 'Archived fixture available to import',
        icon: values['approval'] != null
            ? Icons.verified_outlined
            : Icons.history_outlined,
      ),
    ),
    for (final change in values['changes'] as List)
      _DetailDisclosure(
        storageId: 'amendment/${change['clause']}',
        title: '${label(change['change'])} · ${change['clause']}',
        icon: Icons.difference_outlined,
        children: [
          _ResponsiveGrid(
            minColumnWidth: 260,
            children: [
              panel('Earlier clause', [
                Text('${change['before']?['text'] ?? 'Absent'}'),
              ]),
              panel('Updated clause', [
                Text('${change['after']?['text'] ?? 'Absent'}'),
              ]),
            ],
          ),
        ],
      ),
    if (section == 9) ...[
      const Text(
        'Projected changed outcomes',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      if ((values['projected_changes'] as List).isEmpty)
        const Text('No saved property has a changed result.'),
      for (final change in values['projected_changes'] as List)
        Text(
          '${change['property']} · ${label(change['before'])} → ${label(change['after'])}',
        ),
    ],
    if (values['candidate'] == null)
      FilledButton(
        onPressed: busy
            ? null
            : () => mutate(() async {
                await api.call('amendment/import', method: 'POST');
              }),
        child: const Text('Import synthetic candidate'),
      ),
    if (values['candidate'] != null && values['approval'] == null)
      FilledButton(
        onPressed: busy ? null : () => section == 12 ? approve() : go(12),
        child: Text(
          section == 12 ? 'Record demo approval' : 'Open rule review',
        ),
      ),
  ]);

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
      primary: district,
      primaryFirst: true,
      aside: panel('Synthetic archives', [
        for (final archive in values['synthetic_archives'] as List)
          _DetailDisclosure(
            storageId: 'archive/${archive['checksum']}',
            icon: Icons.inventory_2_outlined,
            title: '${archive['title']} · version ${archive['version']}',
            children: [
              SelectableText('SHA-256 · ${archive['checksum']}'),
              for (final page in archive['pages'] as List) Text(page as String),
            ],
          ),
      ]),
      support: panel('Official research sources', [
        for (final source in values['official_research'] as List)
          if (journeyTracker.district == 'guntur' ||
              !(source['title'] as String).startsWith('Guntur'))
            TextButton(
              onPressed: () => launchUrl(Uri.parse(source['url'] as String)),
              child: Text(source['title'] as String),
            ),
      ]),
    );
  }
}

String label(Object? value) => (value ?? '').toString().replaceAll('_', ' ');

Widget panel(String title, List<Widget> children, {IconData? icon}) => Card(
  margin: const EdgeInsets.only(bottom: 16),
  elevation: 0,
  color: Colors.white,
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
              Icon(icon, color: teal, size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 19,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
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
      'Record synthetic review',
      Icons.rate_review_outlined,
    ),
    content: TextField(
      autofocus: true,
      maxLength: 60,
      decoration: const InputDecoration(labelText: 'Demo reviewer label'),
      onChanged: (value) => setState(() => reviewer = value.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: reviewer.isEmpty
            ? null
            : () => Navigator.pop(context, reviewer),
        child: const Text('Approve fixture'),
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
    required this.busy,
    required this.save,
    required this.preview,
  });
  final Json? existing;
  final bool busy;
  final ValueChanged<Json> save;
  final Future<Json> Function(List<String>) preview;

  @override
  State<PropertyForm> createState() => _PropertyFormState();
}

class _PropertyFormState extends State<PropertyForm> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name;
  late final Map<String, TextEditingController> values;
  late bool jurisdiction, irregular, residential, prior, pending;
  late bool showForm;
  bool reading = false;
  Json? suggestions;
  String? previewError;
  final imported = <String, Json>{};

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
    for (final (index, key) in inputs.keys.indexed) {
      values[key]!.text = example[index];
    }
    setState(() {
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
          documents.add(utf8.decode(bytes));
        }
      }
      final result = await widget.preview(documents);
      if (mounted) setState(() => suggestions = result);
    } catch (error) {
      if (mounted) {
        setState(
          () => previewError = error is FormatException
              ? error.message
              : 'We could not preview these files. Check the format or enter details manually.',
        );
      }
    } finally {
      if (mounted) setState(() => reading = false);
    }
  }

  void useSuggestions() {
    final preview = suggestions!;
    name.text = preview['name'] as String? ?? '';
    final facts = preview['facts'] as Json;
    imported.clear();
    for (final entry in facts.entries) {
      final fact = entry.value as Json;
      imported[entry.key] = fact;
      values[entry.key]!.text = fact['value'].toString();
    }
    setState(() => showForm = true);
  }

  String fieldUnit(String key) =>
      (imported[key]?['unit'] ??
              widget.existing?['facts']?[key]?['unit'] ??
              inputs[key]!.$2)
          as String;

  Json savedFact(String key) {
    final value = values[key]!.text.trim();
    final prior = widget.existing?['facts']?[key] as Json?;
    var provenance = 'user_declared';
    if (imported[key]?['value'].toString() == value) {
      provenance = 'user_confirmed';
    } else if (prior != null && prior['value'].toString() == value) {
      provenance = prior['provenance'] as String? ?? 'user_declared';
    }
    return {'value': value, 'unit': fieldUnit(key), 'provenance': provenance};
  }

  Widget importStep() {
    final preview = suggestions;
    final facts = preview?['facts'] as Json? ?? {};
    final warnings = preview?['warnings'] as Json? ?? {};
    final title = preview?['name'] as String?;
    return _ResponsiveGrid(
      minColumnWidth: 400,
      children: [
        panel('Start with your documents', [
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
                  preview == null
                      ? 'Upload documents'
                      : 'Choose other documents',
                ),
              ),
              OutlinedButton(
                onPressed: reading
                    ? null
                    : () => previewDocuments(example: true),
                child: const Text('Try a sample document'),
              ),
            ],
          ),
          if (reading)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(
                semanticsLabel: 'Reading documents',
              ),
            ),
          if (previewError case final String message)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _Notice(
                icon: Icons.error_outline,
                text: message,
                tone: rust,
              ),
            ),
        ]),
        if (preview != null)
          panel('Review suggested details', [
            if (title == null && facts.isEmpty)
              const Text(
                'No supported values were found. You can enter your details manually.',
              )
            else ...[
              const Text(
                'Check these values against your records before using them. Missing details will stay blank.',
                style: TextStyle(color: muted),
              ),
              if (title != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Property label'),
                  subtitle: Text(title),
                ),
              for (final entry in facts.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(inputs[entry.key]!.$1),
                  trailing: Text(
                    '${entry.value['value']} ${displayUnit(entry.value['unit'] as String)}'
                        .trim(),
                  ),
                ),
            ],
            for (final warning in warnings.entries)
              _Notice(
                icon: Icons.info_outline,
                text:
                    '${inputs[warning.key]?.$1 ?? 'Property label'} · ${warning.value}',
                tone: rust,
              ),
            if (title != null || facts.isNotEmpty)
              FilledButton(
                onPressed: reading ? null : useSuggestions,
                child: const Text('Use these details'),
              ),
          ]),
        panel('Other ways to start', [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: reading
                    ? null
                    : () => setState(() => showForm = true),
                child: const Text('Enter details manually'),
              ),
              TextButton(
                onPressed: reading ? null : fillExample,
                child: const Text('Fill the 120 sq yd example'),
              ),
            ],
          ),
        ]),
      ],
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
        for (final entry in (widget.existing?['facts'] as Json? ?? {}).entries)
          if (!inputs.containsKey(entry.key)) entry.key: entry.value,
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
        final columns = ((constraints.maxWidth + gap) / (150 + gap))
            .floor()
            .clamp(1, fields.length);
        final fieldWidth =
            (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final key in fields)
              SizedBox(
                width: fieldWidth,
                child: TextFormField(
                  controller: values[key],
                  decoration: InputDecoration(
                    labelText: inputs[key]!.$1,
                    suffixText: displayUnit(fieldUnit(key)),
                    helperText: imported.containsKey(key)
                        ? 'From document'
                        : null,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (text) {
                    if (text == null || text.trim().isEmpty) return null;
                    final number = double.tryParse(text);
                    if (number == null || !number.isFinite || number < 0) {
                      return 'Enter a nonnegative number';
                    }
                    if (key == 'floors' && number != number.truncate()) {
                      return 'Enter a whole number';
                    }
                    return null;
                  },
                ),
              ),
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
                  text:
                      'Document details added. You can edit them or save now and complete the proposal later.',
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
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Property label',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a property label'
                      : null,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: jurisdiction,
                  title: const Text('Use the synthetic Guntur jurisdiction'),
                  onChanged: (value) => setState(() => jurisdiction = value!),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: residential,
                  title: const Text('Residential property'),
                  onChanged: (value) => setState(() => residential = value!),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: irregular,
                  title: const Text('Irregular plot'),
                  onChanged: (value) => setState(() => irregular = value!),
                ),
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
                      onChanged: (value) => setState(() => prior = value!),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: pending,
                      title: const Text('Pending application'),
                      onChanged: (value) => setState(() => pending = value!),
                    ),
                  ],
                ),
              ]),
              if (widget.existing == null)
                panel('Measurements and proposal', [
                  ExpansionTile(
                    key: const PageStorageKey('property-measurements'),
                    maintainState: true,
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Review or add measurements'),
                    subtitle: const Text('Optional when you first save'),
                    children: [
                      _ResponsiveGrid(
                        minColumnWidth: 375,
                        children: measurementSections(),
                      ),
                    ],
                  ),
                ])
              else
                _ResponsiveGrid(
                  minColumnWidth: 375,
                  children: measurementSections(),
                ),
              const Text(
                'Blank entries stay unknown. You can add missing details later.',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: widget.busy ? null : submit,
                  icon: const Icon(Icons.check),
                  label: const Text('Save property'),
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
    canvas.drawRect(envelope, Paint()..color = const Color(0xffa6d3a8));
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

class BenefitScreen extends StatefulWidget {
  const BenefitScreen({super.key, required this.api});
  final CivicApi api;

  @override
  State<BenefitScreen> createState() => _BenefitScreenState();
}

class _BenefitScreenState extends State<BenefitScreen> {
  String answer = 'unknown';
  Future<dynamic>? result;

  @override
  Widget build(BuildContext context) => panel('Illustrative housing screen', [
    const Text(
      'This invented criterion demonstrates the engine. See the source explorer for actual PMAY-U guidance.',
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(
      initialValue: answer,
      decoration: const InputDecoration(
        labelText: 'Does the applicant already own a house?',
      ),
      items: const [
        DropdownMenuItem(value: 'unknown', child: Text('Unknown')),
        DropdownMenuItem(value: 'yes', child: Text('Yes')),
        DropdownMenuItem(value: 'no', child: Text('No')),
      ],
      onChanged: (value) => setState(() => answer = value!),
    ),
    const SizedBox(height: 12),
    FilledButton(
      onPressed: () => setState(() {
        result = widget.api.call(
          'benefits',
          method: 'POST',
          body: {'owns_house': answer == 'unknown' ? null : answer == 'yes'},
        );
      }),
      child: const Text('Evaluate synthetic criterion'),
    ),
    FutureBuilder<dynamic>(
      future: result,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(snapshot.error.toString());
        if (snapshot.hasData) {
          return Text(label(snapshot.data['results'][0]['status']));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        return const SizedBox.shrink();
      },
    ),
  ]);
}
