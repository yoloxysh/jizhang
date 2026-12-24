import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../icons.dart';
import '../logic/amount_editor.dart';
import '../models.dart';
import '../theme.dart';
import 'amount_pad.dart';
import 'category_avatar.dart';
import 'db_watch.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LedgerColors.paper,
      appBar: AppBar(title: const Text('分类')),
      body: DbWatch<List<CategoryItem>>(
        seed: const [],
        streamFor: (database) => database.watchCategories(),
        builder: (context, categories) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Material(
                color: LedgerColors.card,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: CategoryAvatar(
                    iconKey: category.iconKey,
                    colorValue: category.colorValue,
                  ),
                  title: Text(category.name),
                  subtitle: Text('预设 ¥${yuanLabel(category.presetCents)}'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: LedgerColors.muted,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            CategoryEditPage(category: category),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CategoryEditPage extends StatefulWidget {
  const CategoryEditPage({super.key, required this.category});

  final CategoryItem category;

  @override
  State<CategoryEditPage> createState() => _CategoryEditPageState();
}

class _CategoryEditPageState extends State<CategoryEditPage> {
  late final TextEditingController _name = TextEditingController(
    text: widget.category.name,
  );
  late final AmountEditor _preset = AmountEditor(widget.category.presetCents);
  late String _iconKey = widget.category.iconKey;
  late int _color = widget.category.colorValue;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 6 || _saving) return;
    setState(() => _saving = true);
    try {
      await AppScope.of(context).saveCategory(
        widget.category.copyWith(
          name: name,
          iconKey: _iconKey,
          colorValue: _color,
          presetCents: _preset.cents,
        ),
      );
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('没有保存，请再试一次')));
      }
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final valid = name.isNotEmpty && name.length <= 6;
    return Scaffold(
      backgroundColor: LedgerColors.paper,
      appBar: AppBar(title: const Text('编辑分类')),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextField(
            controller: _name,
            maxLength: 6,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: '名称', counterText: ''),
          ),
          const SizedBox(height: 16),
          const Text('预设价格', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '¥${_preset.display}',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 10),
          AmountPad(editor: _preset, onChanged: () => setState(() {})),
          const SizedBox(height: 20),
          const Text('图标', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final entry in categoryIcons.entries)
                InkWell(
                  onTap: () => setState(() => _iconKey = entry.key),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _iconKey == entry.key
                          ? Color(_color)
                          : LedgerColors.card,
                      border: Border.all(
                        color: _iconKey == entry.key
                            ? Color(_color)
                            : LedgerColors.line,
                      ),
                    ),
                    child: Icon(
                      entry.value,
                      color: _iconKey == entry.key
                          ? Colors.white
                          : LedgerColors.ink,
                      size: 22,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('颜色', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in categoryPalette)
                InkWell(
                  onTap: () => setState(() => _color = color),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(color),
                      border: Border.all(
                        color: Colors.white,
                        width: _color == color ? 3 : 0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: valid && !_saving ? _save : null,
            child: Text(_saving ? '保存中' : '保存'),
          ),
        ],
      ),
    );
  }
}
