import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Makes [AppState] available to every screen without extra packages.
/// Widgets that call [AppScope.of] rebuild automatically when state changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Read the state and subscribe to changes (use inside `build`).
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in the widget tree');
    return scope!.notifier!;
  }

  /// Read the state without subscribing (use in callbacks such as onPressed).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in the widget tree');
    return scope!.notifier!;
  }
}
