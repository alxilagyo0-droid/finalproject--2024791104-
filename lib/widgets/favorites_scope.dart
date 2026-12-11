import 'package:flutter/widgets.dart';

import '../services/favorites_controller.dart';

/// Makes the [FavoritesController] available to every screen.
///
/// This is a small custom InheritedNotifier, so no state management package
/// is needed: widgets that call [FavoritesScope.of] rebuild when favorites
/// change.
class FavoritesScope extends InheritedNotifier<FavoritesController> {
  const FavoritesScope({
    super.key,
    required FavoritesController controller,
    required super.child,
  }) : super(notifier: controller);

  static FavoritesController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    assert(scope != null, 'No FavoritesScope found in the widget tree.');
    return scope!.notifier!;
  }
}
