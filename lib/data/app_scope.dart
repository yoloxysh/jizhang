import 'package:material_ui/material_ui.dart';

import 'database.dart';

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.database, required super.child});

  final AppDatabase database;

  static AppDatabase of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 不在树上');
    return scope!.database;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => database != oldWidget.database;
}
