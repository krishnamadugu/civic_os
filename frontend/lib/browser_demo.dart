part of 'main.dart';

/// Browser-only sample workspace. Its initial data is exported from the
/// synthetic FastAPI fixtures. All changes belong to this temporary session.
class _BrowserDemoApi extends CivicApi {
  Json? _catalog;
  Future<Json> _load() async => _catalog ??= jsonDecode(
    await rootBundle.loadString('assets/demo/workspace.json'),
  ) as Json;
  Json? _workspace;
  final _edited = <String>{};
  int _nextId = 0;

  static const _documentFields = {
    'document_date',
    'plot_area',
    'property_reference',
    'registration_reference',
    'survey_number',
  };

  @override
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    if (path == 'session') return {'role': _workspace == null ? null : 'user'};
    if (path == 'session/browser-demo' && method == 'POST') {
      _workspace = jsonDecode(jsonEncode(await _load())) as Json;
      _edited.clear();
      return {'role': 'user'};
    }
    if (path == 'session/sign-out' && method == 'POST') {
      _workspace = null;
      return {'role': null};
    }
    if (path == 'listings') return (await _load())['listings'];
    final workspace = _workspace;
    if (workspace == null) throw Exception('Start a demo session first.');
    if (method == 'GET' &&
        const {
          'properties',
          'partners',
          'rules',
          'sources',
          'amendment',
        }.contains(path)) {
      return workspace[path];
    }
    if (path == 'benefits' && method == 'POST') {
      return (workspace['benefits'] as Json)['${body?['owns_house']}'];
    }
    if (path == 'partners' && method == 'POST') {
      final application = {
        'id': 'browser-partner-${_nextId++}',
        'name': body!['name'],
        'role': body['role'],
        'region': body['region'],
        'status': 'pending',
      };
      (workspace['partners']['applications'] as List).add(application);
      return application;
    }
    if (path == 'properties/document-preview' && method == 'POST') {
      return _preview((body!['documents'] as List).cast<String>());
    }
    final parts = Uri.parse(path).pathSegments;
    final properties = (workspace['properties'] as List).cast<Json>();
    final records = workspace['records'] as Json;
    if (path == 'properties' && method == 'POST') {
      final id = 'browser-plot-${_nextId++}';
      final entry = {'id': id, 'profile': body};
      properties.add(entry);
      final template = records.values.first['registration'] as Json;
      records[id] = {
        'registration': {
          ...template,
          'documents': <Json>[],
          'steps': [
            for (final step in (template['steps'] as List).cast<Json>())
              {...step, 'complete': false},
          ],
        },
      };
      _edited.add(id);
      return entry;
    }
    if (parts.length >= 2 && parts.first == 'properties') {
      final id = parts[1];
      final index = properties.indexWhere((item) => item['id'] == id);
      if (index < 0) throw Exception('Sample property not found.');
      if (parts.length == 2 && method == 'PUT') {
        final entry = {'id': id, 'profile': body};
        properties[index] = entry;
        _edited.add(id);
        return entry;
      }
      if (parts.length >= 3) {
        final record = records[id] as Json;
        final registration = record['registration'] as Json;
        final documents = (registration['documents'] as List).cast<Json>();
        switch (parts[2]) {
          case 'report':
            final name = properties[index]['profile']['name'];
            if (_edited.contains(id)) {
              return {
                'property': name,
                'synthetic': true,
                'as_of': workspace['rules']['as_of'],
                'overall': 'unknown',
                'results': <Json>[],
                'documents': _checks(documents),
                'geometry': {
                  'status': 'unknown',
                  'preflight_note': 'Open a seeded sample for a calculated report. New and edited plots require the local preflight engine.',
                },
              };
            }
            return record['report'];
          case 'documents':
            if (parts.length == 3 && method == 'GET') {
              return {'documents': documents, 'checks': _checks(documents)};
            }
            if (parts.length == 3 && method == 'POST') {
              final fields = _fields(body!['text'] as String);
              fields.removeWhere((key, _) => !_documentFields.contains(key));
              if (fields.isEmpty) {
                throw Exception('No supported record fields found.');
              }
              if (documents.any(
                (doc) => mapEquals(doc['fields'] as Map, fields),
              )) {
                throw Exception('Document already exists.');
              }
              final document = {
                'id': 'browser-document-${_nextId++}',
                'fields': fields,
                'confirmed': <String>[],
                'synthetic': true,
                'review_required': false,
              };
              documents.add(document);
              _edited.add(id);
              return document;
            }
            if (parts.length == 4 && method == 'DELETE') {
              documents.removeWhere((entry) => entry['id'] == parts[3]);
              _edited.add(id);
              return {'deleted': true};
            }
            if (parts.length == 5 &&
                parts.last == 'confirm' &&
                method == 'POST') {
              final document = documents.singleWhere(
                (entry) => entry['id'] == parts[3],
              );
              final field = body!['field'] as String;
              if (!(document['fields'] as Map).containsKey(field)) {
                throw Exception('Record field not found.');
              }
              final checked = (document['confirmed'] as List).toSet()
                ..add(field);
              document['confirmed'] = checked.toList();
              return document;
            }
          case 'registration':
            final steps = (registration['steps'] as List).cast<Json>();
            if (parts.length == 4 && method == 'POST') {
              steps.singleWhere((step) => step['id'] == parts[3])['complete'] =
                  true;
            }
            final completed = {
              for (final step in steps)
                if (step['complete'] == true) step['id'],
            };
            return {
              ...registration,
              'checks': _checks(documents),
              'steps': [
                for (final step in steps)
                  {
                    ...step,
                    'suggested_next':
                        step['complete'] != true &&
                        completed.containsAll(
                          step['suggested_dependencies'] as List,
                        ),
                  },
              ],
            };
        }
      }
    }
    throw Exception('This action requires the local CivicOS server.');
  }

  Map<String, String> _fields(String text) {
    final fields = <String, String>{};
    final repeated = <String>{};
    for (final line in const LineSplitter().convert(text)) {
      final separator = line.indexOf(':');
      if (separator < 1) continue;
      final key = line.substring(0, separator).trim().toLowerCase();
      final value = line.substring(separator + 1).trim();
      if (value.isEmpty || value.length > 120) continue;
      if (fields.containsKey(key)) repeated.add(key);
      fields[key] = value;
    }
    fields.removeWhere((key, _) => repeated.contains(key));
    return fields;
  }

  Json _preview(List<String> documents) {
    final fields = documents.map(_fields).toList();
    final facts = <String, Json>{};
    final warnings = <String, String>{};
    const measures = {
      'width',
      'depth',
      'plot_area',
      'road_width',
      'front',
      'rear',
      'left',
      'right',
      'height',
      'floors',
      'footprint',
      'floor_area',
    };
    final names = fields
        .map((field) => field['property_reference'])
        .whereType<String>()
        .toSet();
    if (names.length > 1) warnings['property_reference'] = 'Records disagree.';
    for (final key in measures) {
      final values = fields
          .map((field) => field[key])
          .whereType<String>()
          .toSet();
      if (values.isEmpty) continue;
      if (values.length > 1) {
        warnings[key] =
            'Records disagree. Enter a verified sample value manually.';
        continue;
      }
      final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(m2|yd2|ft2|m|ft|count)$')
          .firstMatch(values.single);
      if (match == null) {
        warnings[key] = 'Enter the measurement and unit manually.';
      } else {
        facts[key] = {'value': match[1], 'unit': match[2]};
      }
    }
    return {
      'name': names.length == 1 && names.single.length <= 60
          ? names.single
          : null,
      'facts': facts,
      'warnings': warnings,
    };
  }

  List<Json> _checks(List<Json> documents) => [
    for (final field in _documentFields)
      {
        'field': field,
        'conflict': _conflict(documents, field),
        'missing_or_unusable': [
          for (final document in documents)
            if (_comparable(field, document['fields'][field] as String?) ==
                null)
              document['id'],
        ],
        'awaiting_confirmation': [
          for (final document in documents)
            if ((document['fields'] as Map).containsKey(field) &&
                !(document['confirmed'] as List).contains(field))
              document['id'],
        ],
      },
  ];

  bool _conflict(List<Json> documents, String field) {
    if (field == 'registration_reference' || field == 'document_date') {
      return false;
    }
    final values = documents
        .map((doc) => _comparable(field, doc['fields'][field] as String?))
        .whereType<Object>()
        .toSet();
    if (field != 'plot_area') return values.length > 1;
    final areas = values.cast<double>().toList()..sort();
    return areas.length > 1 && areas.last - areas.first > .01;
  }

  Object? _comparable(String field, String? value) {
    if (value == null || field != 'plot_area') {
      return value?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    }
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.length != 2) return null;
    final number = double.tryParse(parts.first);
    final factor = const {
      'm2': 1.0,
      'yd2': .83612736,
      'ft2': .09290304,
    }[parts.last];
    return number == null || !number.isFinite || number <= 0 || factor == null
        ? null
        : number * factor;
  }
}
