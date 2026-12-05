import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Shows the standard loading, error, empty or data state for an [AsyncValue].
///
/// Screens use this instead of handling each state themselves, so every
/// screen behaves the same way.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.isEmpty,
    this.empty,
    this.onRetry,
  });

  final AsyncValue<T> value;

  /// Builds the screen content when data is available and not empty.
  final Widget Function(T data) data;

  /// Decides whether loaded data counts as empty. When null, data is never
  /// treated as empty.
  final bool Function(T data)? isEmpty;

  /// Widget for the empty state. Defaults to [EmptyView].
  final Widget? empty;

  /// Called by the Retry button in the error state.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) =>
        (isEmpty?.call(value) ?? false)
            ? (empty ?? const EmptyView())
            : data(value),
      AsyncError(:final error) => ErrorView(error: error, onRetry: onRetry),
      AsyncLoading() => const LoadingView(),
    };
  }
}
