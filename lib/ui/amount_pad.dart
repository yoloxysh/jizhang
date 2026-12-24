import 'package:material_ui/material_ui.dart';

import '../logic/amount_editor.dart';
import '../theme.dart';

const amountSteps = <(int, String)>[
  (-1000, '-10'),
  (-500, '-5'),
  (-100, '-1'),
  (100, '+1'),
  (500, '+5'),
  (1000, '+10'),
];

const amountKeys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'];

class AmountPad extends StatelessWidget {
  const AmountPad({super.key, required this.editor, required this.onChanged});

  final AmountEditor editor;
  final VoidCallback onChanged;

  void _tap(String key) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (key == '⌫') {
      editor.backspace();
    } else if (key == '.') {
      editor.pushDot();
    } else {
      editor.pushDigit(int.parse(key));
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (final (delta, label) in amountSteps)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _StepKey(
                    label: label,
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      editor.addCents(delta);
                      onChanged();
                    },
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: amountKeys.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 48,
            crossAxisSpacing: 8,
            mainAxisSpacing: 6,
          ),
          itemBuilder: (context, index) {
            final keyLabel = amountKeys[index];
            return _PadKey(label: keyLabel, onTap: () => _tap(keyLabel));
          },
        ),
      ],
    );
  }
}

class _StepKey extends StatelessWidget {
  const _StepKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LedgerColors.paper,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: LedgerColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LedgerColors.paper,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: LedgerColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
