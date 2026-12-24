import 'package:material_ui/material_ui.dart';

import 'data/app_scope.dart';
import 'data/database.dart';
import 'theme.dart';
import 'ui/shell.dart';

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      database: database,
      child: MaterialApp(
        title: '记账',
        debugShowCheckedModeBanner: false,
        locale: const Locale('zh', 'CN'),
        supportedLocales: const [Locale('zh', 'CN'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildLedgerTheme(),
        home: const MainShell(),
      ),
    );
  }
}
