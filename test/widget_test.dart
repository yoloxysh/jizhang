import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/app.dart';
import 'package:jizhang/data/database.dart';
import 'package:jizhang/models.dart';
import 'package:jizhang/theme.dart';
import 'package:jizhang/ui/amount_sheet.dart';
import 'package:jizhang/ui/radial_pad.dart';
import 'package:jizhang/ui/report_page.dart';
import 'package:material_ui/material_ui.dart';

CategoryItem sample(int id, String name, int preset) {
  return CategoryItem(
    id: id,
    name: name,
    iconKey: 'restaurant',
    colorValue: 0xFFE07A3D,
    presetCents: preset,
    sortOrder: id,
  );
}

Widget harness(Widget home) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: buildLedgerTheme(),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
  });

  testWidgets('long press and drag up selects the top category', (
    tester,
  ) async {
    final categories = [
      sample(1, '餐饮', 2800),
      sample(2, '通勤', 400),
      sample(3, '烟酒', 2000),
      sample(4, '购物', 5000),
    ];
    CategoryItem? selected;
    var taps = 0;
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: SizedBox(
            width: 360,
            height: 520,
            child: RadialPad(
              categories: categories,
              onTap: () => taps++,
              onSelected: (category) => selected = category,
            ),
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(RadialPad));
    final gesture = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.text('松手取消'), findsOneWidget);
    await gesture.moveBy(const Offset(0, -150));
    await tester.pump();
    expect(find.text('餐饮 · 预设 ¥28.00'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(selected?.name, '餐饮');
    expect(taps, 0);
    expect(find.text('餐饮 · 预设 ¥28.00'), findsNothing);
  });

  testWidgets('dragging back to the center cancels', (tester) async {
    CategoryItem? selected;
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: SizedBox(
            width: 360,
            height: 520,
            child: RadialPad(
              categories: [sample(1, '餐饮', 2800), sample(2, '通勤', 400)],
              onTap: () {},
              onSelected: (category) => selected = category,
            ),
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byType(RadialPad));
    final gesture = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 320));
    await gesture.moveBy(const Offset(0, -150));
    await gesture.moveBy(const Offset(0, 150));
    await gesture.up();
    await tester.pump();
    expect(selected, isNull);
  });

  testWidgets('a short tap opens the plain entry', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 520,
              child: RadialPad(
                categories: [sample(1, '餐饮', 2800)],
                onTap: () => taps++,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(RadialPad));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('amount sheet starts from the preset and accepts a new price', (
    tester,
  ) async {
    late BuildContext host;
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: Builder(
            builder: (context) {
              host = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    final future = showExpenseSheet(
      context: host,
      categories: [sample(1, '餐饮', 2800), sample(2, '通勤', 400)],
      selected: sample(1, '餐饮', 2800),
    );
    await tester.pumpAndSettle();
    expect(find.text('¥28.00'), findsOneWidget);
    expect(find.text('预设价格，点数字重新输入'), findsOneWidget);
    await tester.tap(find.text('5'));
    await tester.pump();
    expect(find.text('¥5.00'), findsOneWidget);
    await tester.ensureVisible(find.text('记下'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('记下'));
    await tester.pumpAndSettle();
    final outcome = await future;
    expect(outcome?.draft?.amountCents, 500);
    expect(outcome?.draft?.categoryId, 1);
  });

  testWidgets('plus one keeps the category and adds a yuan', (tester) async {
    late BuildContext host;
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: Builder(
            builder: (context) {
              host = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    final future = showExpenseSheet(
      context: host,
      categories: [sample(1, '通勤', 400)],
      selected: sample(1, '通勤', 400),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('+1'));
    await tester.pump();
    await tester.ensureVisible(find.text('记下'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('记下'));
    await tester.pumpAndSettle();
    expect((await future)?.draft?.amountCents, 500);
  });

  testWidgets('report summary shows the total and category share', (
    tester,
  ) async {
    final food = sample(1, '餐饮', 2800);
    final ride = sample(2, '通勤', 400);
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: ReportSummary(
            title: '今天',
            expenses: [
              ExpenseItem(
                id: 1,
                categoryId: 1,
                amountCents: 2800,
                occurredAt: DateTime(2026, 12, 24, 12),
                category: food,
              ),
              ExpenseItem(
                id: 2,
                categoryId: 2,
                amountCents: 400,
                occurredAt: DateTime(2026, 12, 24, 8),
                category: ride,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('今天'), findsOneWidget);
    expect(find.text('¥32.00'), findsOneWidget);
    expect(find.text('共 2 笔'), findsOneWidget);
    expect(find.text('餐饮'), findsWidgets);
    expect(find.text('88%'), findsOneWidget);
  });

  testWidgets('home shows today spend on a phone-sized screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(LedgerApp(database: database));
    await tester.pump();

    expect(find.text('今日支出'), findsOneWidget);
    expect(find.text('今天还没有支出'), findsOneWidget);
    expect(find.text('轻点记账，长按后拖到分类'), findsOneWidget);
    expect(find.text('流水'), findsOneWidget);
    expect(find.text('报表'), findsOneWidget);

    // Drift keeps a zero-length timer after a stream is cancelled. Advance
    // fake time so that timer fires, then close the database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await database.close();
  });
}
