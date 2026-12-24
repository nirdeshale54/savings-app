import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../models.dart';
import '../state/savings_controller.dart';
import 'add_saving_sheet.dart';
import 'theme.dart';

const _tabNames = {Period.daily: 'Daily', Period.weekly: 'Weekly', Period.monthly: 'Monthly'};
const _units = {Period.daily: 'day', Period.weekly: 'week', Period.monthly: 'month'};
const _short = {Period.daily: 'Day', Period.weekly: 'Wk', Period.monthly: 'Month'};
const _columns = {Period.daily: 5, Period.weekly: 6, Period.monthly: 3};

class BoxScreen extends StatefulWidget {
  const BoxScreen(this.c, {super.key});
  final SavingsController c;

  @override
  State<BoxScreen> createState() => _BoxScreenState();
}

class _BoxScreenState extends State<BoxScreen> {
  var _period = Period.daily;

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save. Try again.')));
      }
    }
  }

  Future<void> _editBase() async {
    final p = _period;
    final value = await askNumber(context, 'Base amount (Rs)', widget.c.base(p), maxBase);
    if (value != null) await _run(() => widget.c.setBase(p, value));
  }

  Future<void> _startAgain() async {
    final p = _period;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start again?'),
        content: const Text('The boxes are cleared. Savings you recorded stay in your charts.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear boxes')),
        ],
      ),
    );
    if (yes == true) await _run(() => widget.c.startAgain(p));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: widget.c, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final c = widget.c;
    if (c.loadError != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(c.loadError!)));
    }
    final p = _period;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Savings box chart', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            Text(
              'Each box: ${_units[p]} number × ${rupees(c.base(p))}. Tap when saved.',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final tab in Period.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: TextButton(
                        key: Key('tab-${tab.name}'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          backgroundColor: tab == p ? Colors.white : const Color(0xFFE2E8E6),
                          foregroundColor: tab == p ? teal : ink,
                        ),
                        onPressed: () => setState(() => _period = tab),
                        child: Text(_tabNames[tab]!),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${rupees(c.boxSaved(p))} saved',
                    key: const Key('saved'),
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${c.boxDone(p)} of ${p.boxCount} boxes · target ${rupees(c.boxTarget(p))}',
                    key: const Key('progress'),
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns[p]!,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                mainAxisExtent: 56,
              ),
              itemCount: p.boxCount,
              itemBuilder: (context, i) => _box(p, i + 1),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: const Key('baseButton'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: c.isBaseLocked(p) ? null : _editBase,
                  child: const Text('Change base amount'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: c.isBaseLocked(p) ? _startAgain : null,
                  child: const Text('Start again'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(Period p, int n) {
    final c = widget.c;
    final on = c.isTicked(p, n);
    final amount = n * c.base(p);
    final colour = on ? Colors.white : ink;
    return Semantics(
      button: true,
      selected: on,
      label: '${_short[p]} $n, ${rupees(amount)}',
      excludeSemantics: true,
      onTap: () => _run(() => c.toggleBox(p, n)),
      child: Material(
        color: on ? teal : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: on ? teal : const Color(0xFFB9C6C2)),
        ),
        child: InkWell(
          key: Key('box-$n'),
          onTap: () => _run(() => c.toggleBox(p, n)),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('${_short[p]} $n', style: TextStyle(fontSize: 11, color: colour)),
                  // Grouped like other amounts, without the "Rs".
                  Text(rupees(amount).substring(3),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colour)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
