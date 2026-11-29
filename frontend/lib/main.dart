import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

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

const ink = Color(0xff123733);
const paper = Color(0xfff4f6f1);
const mint = Color(0xffdbebde);
const rust = Color(0xff8d422e);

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
];

class CivicOS extends StatelessWidget {
  const CivicOS({super.key, this.api});
  final CivicApi? api;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CivicOS Property Preflight Engine',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: ink, surface: paper),
      scaffoldBackgroundColor: paper,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
    ),
    home: Workspace(api: api ?? CivicApi()),
  );
}

class Workspace extends StatefulWidget {
  const Workspace({super.key, required this.api});
  final CivicApi api;

  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  int section = 0;
  String? propertyId;
  String? error;
  bool busy = false;
  List<dynamic> properties = [];
  late Future<dynamic> content;

  CivicApi get api => widget.api;

  @override
  void initState() {
    super.initState();
    content = load();
  }

  Future<dynamic> load() async {
    final destination = section;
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
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        children: [
          const ListTile(
            leading: Icon(Icons.layers_outlined, color: Color(0xffbbdfac)),
            title: Text(
              'CivicOS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (final (index, destination) in destinations.indexed)
            ListTile(
              dense: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              selected: section == index,
              selectedTileColor: const Color(0xff315951),
              textColor: Colors.white,
              iconColor: const Color(0xffc6ddd2),
              selectedColor: Colors.white,
              leading: Icon(destination.$2),
              title: Text(destination.$1),
              onTap: busy
                  ? null
                  : () {
                      if (drawer) Navigator.pop(context);
                      go(index);
                    },
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 820;
      return Scaffold(
        appBar: desktop ? null : AppBar(title: const Text('CivicOS')),
        drawer: desktop ? null : Drawer(child: navigation(true)),
        body: Row(
          children: [
            if (desktop) SizedBox(width: 235, child: navigation(false)),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(desktop ? 36 : 18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1060),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'GUNTUR  /  SYNTHETIC DEMONSTRATION',
                          style: TextStyle(
                            color: rust,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          destinations[section].$1,
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 18),
                        if (section >= 3 &&
                            section <= 8 &&
                            properties.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: DropdownButtonFormField<String>(
                              key: ValueKey(propertyId),
                              initialValue: propertyId,
                              decoration: const InputDecoration(
                                labelText: 'Selected property',
                              ),
                              items: [
                                for (final item in properties)
                                  DropdownMenuItem<String>(
                                    value: item['id'] as String,
                                    child: Text(
                                      item['profile']['name'] as String,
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
                          Text(error!, style: const TextStyle(color: rust)),
                        FutureBuilder<dynamic>(
                          future: content,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState !=
                                ConnectionState.done) {
                              return const Center(
                                child: CircularProgressIndicator(),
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
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget screen(dynamic data) {
    if (section == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Property Preflight Engine',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Check a residential project, reconcile property documents, and see what changes when a rule is amended.',
                  style: TextStyle(color: Color(0xffdbeadf), fontSize: 16),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: mint,
                    foregroundColor: ink,
                  ),
                  onPressed: () => go(2),
                  child: const Text('Create a property'),
                ),
              ],
            ),
          ),
          panel('Your workspace', [
            Text(
              '${properties.length} saved ${properties.length == 1 ? 'property' : 'properties'}',
            ),
            TextButton(
              onPressed: () => go(1),
              child: const Text('Open properties'),
            ),
          ]),
          panel('Demonstration scope', [
            const Text(
              'Use invented property details and synthetic documents. CivicOS is an independent decision-support project. This release evaluates invented thresholds only.',
            ),
          ]),
        ],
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
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              propertyId = item['id'] as String;
              go(3);
            },
          ),
        TextButton(
          onPressed: () => go(2),
          child: const Text('Create property'),
        ),
      ]);
    }
    if (section == 2) return propertyForm();
    if (section >= 3 && section <= 8 && propertyId == null) {
      return panel('Choose a property', [
        TextButton(
          onPressed: () => go(1),
          child: const Text('Open my properties'),
        ),
      ]);
    }
    final Json values = data as Json? ?? {};
    return switch (section) {
      3 => propertyForm(
        existing:
            (properties.firstWhere((item) => item['id'] == propertyId)
                    as Json)['profile']
                as Json,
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

  Widget propertyForm({Json? existing}) => PropertyForm(
    key: ValueKey(propertyId ?? 'new'),
    existing: existing,
    busy: busy,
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
        go(3);
      }
    }),
  );

  Widget construction(Json geometry) => panel('Rectangular plot geometry', [
    Text(label(geometry['status'])),
    if (geometry['preflight_note'] case final String note) Text(note),
    if (geometry['status'] == 'calculated') ...[
      const SizedBox(height: 14),
      SizedBox(
        height: 270,
        child: InteractiveViewer(
          maxScale: 4,
          child: CustomPaint(painter: PlotPainter(geometry)),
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
      ExpansionTile(
        title: Text('Record ${(doc['id'] as String).substring(0, 8)}'),
        children: [
          for (final entry in (doc['fields'] as Json).entries)
            ListTile(
              title: Text('${label(entry.key)} · ${entry.value}'),
              trailing: (doc['confirmed'] as List).contains(entry.key)
                  ? const Text('Confirmed')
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

  Widget report(
    Json values,
  ) => panel('Synthetic preflight · ${values['property']}', [
    Text(
      'Outcome · ${label(values['overall'])}',
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    Text('Fixture evaluation date · ${values['as_of']}'),
    if (values['geometry']['preflight_note'] case final String note) Text(note),
    if ((values['results'] as List).isEmpty)
      const Text('The property falls outside the supported scenario.'),
    for (final result in values['results'] as List)
      ExpansionTile(
        title: Text(result['title'] as String),
        subtitle: Text('${label(result['status'])} · ${result['reason']}'),
        children: [
          Text(
            '${result['source']['source_id']} · v${result['source']['version']} · page ${result['source']['page']} · ${result['source']['clause']}',
          ),
          Text(result['source']['excerpt'] as String),
        ],
      ),
    TextButton(onPressed: () => go(4), child: const Text('View geometry')),
    TextButton(onPressed: () => go(5), child: const Text('Review documents')),
  ]);

  Widget amendment(Json values) => panel('Synthetic front-setback amendment', [
    Text('Fixture effective date · ${values['effective_from']}'),
    Text(
      values['approval'] != null
          ? 'Approved for synthetic execution'
          : values['candidate'] != null
          ? 'Awaiting demo review'
          : 'Archived fixture available to import',
    ),
    for (final change in values['changes'] as List)
      ListTile(
        title: Text('${label(change['change'])} · ${change['clause']}'),
        subtitle: Text(
          '${change['before']?['text'] ?? 'Absent'}\n${change['after']?['text'] ?? 'Absent'}',
        ),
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

  Widget sources(Json values) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      panel('Synthetic archives', [
        for (final archive in values['synthetic_archives'] as List)
          ExpansionTile(
            title: Text('${archive['title']} · version ${archive['version']}'),
            children: [
              SelectableText('SHA-256 · ${archive['checksum']}'),
              for (final page in archive['pages'] as List) Text(page as String),
            ],
          ),
      ]),
      panel('Official research sources', [
        for (final source in values['official_research'] as List)
          TextButton(
            onPressed: () => launchUrl(Uri.parse(source['url'] as String)),
            child: Text(source['title'] as String),
          ),
      ]),
    ],
  );
}

String label(Object? value) => (value ?? '').toString().replaceAll('_', ' ');

Widget panel(String title, List<Widget> children) => Card(
  margin: const EdgeInsets.only(bottom: 16),
  elevation: 0,
  color: Colors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: Color(0xffdbe5dc)),
  ),
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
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
    title: const Text('Record synthetic review'),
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
  });
  final Json? existing;
  final bool busy;
  final ValueChanged<Json> save;

  @override
  State<PropertyForm> createState() => _PropertyFormState();
}

class _PropertyFormState extends State<PropertyForm> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name;
  late final Map<String, TextEditingController> values;
  late bool jurisdiction, irregular, residential, prior, pending;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    name = TextEditingController(text: existing?['name'] as String? ?? '');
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
    setState(() => jurisdiction = true);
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
            entry.key: {
              'value': values[entry.key]!.text.trim(),
              'unit': entry.value.$2,
              'provenance': 'user_declared',
            },
      },
    });
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: panel('Property inputs', [
      if (widget.existing == null)
        TextButton(
          onPressed: fillExample,
          child: const Text('Fill the 120 sq yd example'),
        ),
      TextFormField(
        controller: name,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Property label'),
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
      const Text(
        'Measurements are recorded as user-declared. Blank entries remain unknown.',
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final entry in inputs.entries)
            SizedBox(
              width: 205,
              child: TextFormField(
                controller: values[entry.key],
                decoration: InputDecoration(
                  labelText: entry.value.$1,
                  suffixText: entry.value.$2,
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
                  if (entry.key == 'floors' && number != number.truncate()) {
                    return 'Enter a whole number';
                  }
                  return null;
                },
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: widget.busy ? null : submit,
        child: const Text('Save property'),
      ),
    ]),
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
    final plot = Rect.fromLTWH(12, 12, width * scale, depth * scale);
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
