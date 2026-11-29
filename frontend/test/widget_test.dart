import 'package:civicos_frontend/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class DemoApi extends CivicApi {
  Json? saved;

  @override
  Future<dynamic> call(String path, {String method = 'GET', Json? body}) async {
    if (method == 'POST') {
      saved = {'id': 'demo', 'profile': body};
      return saved;
    }
    return [if (saved != null) saved];
  }
}

void main() {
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
    expect(find.text('GUNTUR  /  SYNTHETIC DEMONSTRATION'), findsOneWidget);
  });
}
