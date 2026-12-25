import 'package:coo/data/content.dart';
import 'package:coo/data/country_rules.dart';
import 'package:coo/data/sources.dart';
import 'package:coo/widgets/links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show openSample, pumpApp, scrollTo, tapTab, tapText;

/// Steps about paperwork, packing and choosing, with no health advice in them.
const _notHealth = {
  'plan-money', 'preg-work', 'preg-classes', 'preg-nursery', 'preg-plan', //
  'preg-bag', 'baby-register', 'baby-insurance', 'tod-childcare',
  'pre-apply', 'pre-docs', 'sch-research', 'sch-register', 'sch-docs',
  'sch-ready', 'sch-first-day',
};

void main() {
  late List<String> opened;

  setUp(() {
    opened = [];
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async {
            if (call.method == 'launch') {
              opened.add((call.arguments as Map)['url'] as String);
            }
            return true;
          },
        );
  });

  test('every health step has an official source, in every country', () {
    expect(
      stepSources.keys.toSet().difference({for (final s in journeySteps) s.id}),
      isEmpty,
      reason: 'a source for a step that no longer exists',
    );
    for (final country in [null, 'SG', 'US', 'GB', 'AU']) {
      for (final step in stepsForCountry(country)) {
        final source = sourceOf(step);
        expect(
          source != null,
          !_notHealth.contains(step.id),
          reason: '${step.id} in $country',
        );
        if (source != null) expect(Uri.parse(source.url).scheme, 'https');
      }
    }
  });

  testWidgets('a step’s source opens its official page', (tester) async {
    await pumpApp(tester);
    await openSample(tester);
    await tapText(tester, 'Glucose screening test');
    await scrollTo(tester, 'Source: NHS (UK): Gestational diabetes');
    await tapText(tester, 'Source: NHS (UK): Gestational diabetes');
    expect(opened, ['https://www.nhs.uk/conditions/gestational-diabetes/']);
  });

  testWidgets('Family: health sources, Privacy Policy and Terms open', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSample(tester);
    await tapTab(tester, 'Family');
    for (final label in ['Privacy Policy', 'Terms of Use']) {
      await scrollTo(tester, label);
      await tapText(tester, label);
    }
    expect(opened, [privacyPolicyUrl, termsUrl]);
    await tapText(tester, 'See the health sources');
    expect(find.text('Health sources'), findsOneWidget);
    await tapText(tester, 'NHS (UK): Infertility');
    expect(opened.last, 'https://www.nhs.uk/conditions/infertility/');
  });
}
