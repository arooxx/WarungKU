import 'package:material_ui/material_ui.dart';
import '../../data/state/warung_store.dart';

class StoreScope extends InheritedNotifier<WarungStore> {
  const StoreScope({
    super.key,
    required WarungStore store,
    required super.child,
  }) : super(notifier: store);

  static WarungStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope not found in widget tree');
    return scope!.notifier!;
  }

  static WarungStore read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<StoreScope>();
    assert(element != null, 'StoreScope not found in widget tree');
    return (element!.widget as StoreScope).notifier!;
  }
}
