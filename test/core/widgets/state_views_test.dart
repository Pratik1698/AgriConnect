import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/widgets/async_value_view.dart';
import 'package:agriconnect/core/widgets/empty_view.dart';
import 'package:agriconnect/core/widgets/error_view.dart';
import 'package:agriconnect/core/widgets/loading_view.dart';
import 'package:agriconnect/core/widgets/offline_banner.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_localized.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final mr = lookupAppLocalizations(const Locale('mr'));

  group('LoadingView', () {
    testWidgets('shows a progress indicator with a screen-reader label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpLocalized(tester, const LoadingView());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel(en.commonLoading), findsOneWidget);
      semantics.dispose();
    });
  });

  group('ErrorView', () {
    testWidgets('shows the localized message and a working Retry button', (
      tester,
    ) async {
      var retried = 0;
      await pumpLocalized(
        tester,
        ErrorView(
          error: const NoConnectionException(),
          onRetry: () => retried++,
        ),
      );
      expect(find.text(en.errorNoConnection), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      await tester.tap(find.text(en.commonRetry));
      expect(retried, 1);
    });

    testWidgets('Retry button is at least 48 dp tall', (tester) async {
      await pumpLocalized(
        tester,
        ErrorView(error: const ServerException(), onRetry: () {}),
      );
      final size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('hides Retry when no callback is given', (tester) async {
      await pumpLocalized(tester, const ErrorView(error: ServerException()));
      expect(find.text(en.commonRetry), findsNothing);
    });

    testWidgets('shows Marathi text in Marathi', (tester) async {
      await pumpLocalized(
        tester,
        ErrorView(error: const ServerException(), onRetry: () {}),
        locale: const Locale('mr'),
      );
      expect(find.text(mr.errorServer), findsOneWidget);
      expect(find.text(mr.commonRetry), findsOneWidget);
    });
  });

  group('EmptyView', () {
    testWidgets('shows the default message', (tester) async {
      await pumpLocalized(tester, const EmptyView());
      expect(find.text(en.emptyDefault), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('shows a custom message and a working action', (tester) async {
      var tapped = 0;
      await pumpLocalized(
        tester,
        EmptyView(
          message: 'No drone services here yet.',
          actionLabel: 'Try a nearby taluka',
          onAction: () => tapped++,
        ),
      );
      expect(find.text('No drone services here yet.'), findsOneWidget);
      await tester.tap(find.text('Try a nearby taluka'));
      expect(tapped, 1);
    });
  });

  group('OfflineBanner', () {
    testWidgets('states only that the phone is offline', (tester) async {
      await pumpLocalized(tester, const OfflineBanner());
      expect(find.text(en.offlineBanner), findsOneWidget);
      // Must not suggest cached data, which does not exist yet.
      expect(en.offlineBanner.toLowerCase(), isNot(contains('showing')));
      expect(en.offlineBanner.toLowerCase(), isNot(contains('saved')));
      expect(en.offlineBanner.toLowerCase(), isNot(contains('cached')));
    });

    testWidgets('is shown in Marathi', (tester) async {
      await pumpLocalized(
        tester,
        const OfflineBanner(),
        locale: const Locale('mr'),
      );
      expect(find.text(mr.offlineBanner), findsOneWidget);
    });
  });

  group('AsyncValueView', () {
    Widget view(AsyncValue<List<String>> value, {VoidCallback? onRetry}) {
      return AsyncValueView<List<String>>(
        value: value,
        isEmpty: (items) => items.isEmpty,
        onRetry: onRetry,
        data: (items) => Text('items: ${items.join(',')}'),
      );
    }

    testWidgets('loading shows LoadingView', (tester) async {
      await pumpLocalized(tester, view(const AsyncLoading()));
      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error shows ErrorView with Retry', (tester) async {
      var retried = 0;
      await pumpLocalized(
        tester,
        view(
          AsyncError(const RequestTimeoutException(), StackTrace.empty),
          onRetry: () => retried++,
        ),
      );
      expect(find.text(en.errorTimeout), findsOneWidget);
      await tester.tap(find.text(en.commonRetry));
      expect(retried, 1);
    });

    testWidgets('empty data shows EmptyView', (tester) async {
      await pumpLocalized(tester, view(const AsyncData([])));
      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('data shows the content', (tester) async {
      await pumpLocalized(tester, view(const AsyncData(['a', 'b'])));
      expect(find.text('items: a,b'), findsOneWidget);
    });
  });

  group('no overflow on a small phone at 200% text in Marathi', () {
    final cases = <String, Widget>{
      'ErrorView': ErrorView(
        error: const NoConnectionException(),
        onRetry: () {},
      ),
      'EmptyView': EmptyView(actionLabel: 'पुढे', onAction: () {}),
      'OfflineBanner': const OfflineBanner(),
    };
    cases.forEach((name, widget) {
      testWidgets(name, (tester) async {
        useSmallPhoneScreen(tester);
        await pumpLocalized(
          tester,
          widget,
          locale: const Locale('mr'),
          textScale: 2.0,
        );
        expect(tester.takeException(), isNull);
      });
    });
  });
}
