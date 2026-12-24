import 'package:material_ui/material_ui.dart';

import '../state/savings_controller.dart';

/// Whole rupees from typed text; commas are allowed. Null if not valid.
int? parseAmount(String text, {int max = maxAmount}) {
  final digits = text.replaceAll(',', '').trim();
  if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
  final value = int.tryParse(digits);
  return value == null || value < 1 || value > max ? null : value;
}

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String shortDate(DateTime d) => '${weekdays[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';

/// Asks for one whole number. Null if cancelled.
Future<int?> askNumber(BuildContext context, String title, int initial, int max) {
  var text = '$initial';
  String? error;
  return showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          key: const Key('numberField'),
          initialValue: text,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(errorText: error),
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = parseAmount(text, max: max);
              if (value == null) {
                setState(() => error = 'Enter a whole number from 1 to $max');
              } else {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

Future<void> showAddSaving(BuildContext context, SavingsController c) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddSaving(c),
    );

class _AddSaving extends StatefulWidget {
  const _AddSaving(this.c);
  final SavingsController c;

  @override
  State<_AddSaving> createState() => _AddSavingState();
}

class _AddSavingState extends State<_AddSaving> {
  var _text = '';
  String? _error;
  DateTime? _picked;
  var _saving = false;

  Future<void> _save() async {
    final amount = parseAmount(_text);
    if (amount == null) {
      setState(() => _error = 'Enter a whole amount from 1 to 10,00,000');
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.c.addSaving(amount, _picked ?? widget.c.today);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = _picked ?? widget.c.today;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('amountField'),
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Amount (Rs)', errorText: _error, errorMaxLines: 2),
              onChanged: (v) => _text = v,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: widget.c.today,
                );
                if (picked != null && mounted) setState(() => _picked = picked);
              },
              child: Text('Date: ${shortDate(date)} ${date.year}'),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
