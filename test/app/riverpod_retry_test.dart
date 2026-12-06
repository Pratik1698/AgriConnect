import 'package:agriconnect/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Counts how often a provider that always fails is run, waiting long
/// enough for Riverpod's default retries (200 ms, 400 ms, ...) to happen.
///
/// The parameter type is written out because Riverpod's own `Retry` typedef
/// is internal, and `flutter_test` exports an unrelated `Retry` annotation.
Future<int> _countRunsOfFailingProvider({
  Duration? Function(int retryCount, Object error)? retry,
}) async {
  var runs = 0;
  final failing = FutureProvider<int>((ref) async {
    runs++;
    throw Exception('always fails');
  });

  final container = ProviderContainer(retry: retry);
  addTearDown(container.dispose);
  final subscription = container.listen(failing, (_, _) {});
  addTearDown(subscription.close);

  await Future<void>.delayed(const Duration(milliseconds: 1500));
  return runs;
}

void main() {
  test(
    'control: without our setting, Riverpod 3 retries automatically',
    () async {
      // Proves the test below can detect automatic retries.
      expect(await _countRunsOfFailingProvider(), greaterThan(1));
    },
  );

  test('disableAutomaticRetry: a failing provider runs only once', () async {
    expect(await _countRunsOfFailingProvider(retry: disableAutomaticRetry), 1);
  });

  test('the app root uses disableAutomaticRetry', () async {
    SharedPreferences.setMockInitialValues({});
    final root = buildAppRoot(
      preferences: await SharedPreferences.getInstance(),
    );
    expect(root, isA<ProviderScope>());
    expect((root as ProviderScope).retry, disableAutomaticRetry);
  });
}
