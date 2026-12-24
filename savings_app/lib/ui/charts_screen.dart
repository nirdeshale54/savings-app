import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../logic/periods.dart';
import '../models.dart';
import '../state/savings_controller.dart';
import 'add_saving_sheet.dart';
import 'bar_chart.dart';
import 'theme.dart';

const _tabNames = {Period.daily: 'Daily', Period.weekly: 'Weekly', Period.monthly: 'Monthly'};
const _units = {Period.daily: 'day', Period.weekly: 'week', Period.monthly: 'month'};
const _headings = {
  Period.daily: 'Saved in the last 7 days',
  Period.weekly: 'Saved in the last 6 weeks',
  Period.monthly: 'Saved in the last 6 months',
};
const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

class ChartsScreen extends StatefulWidget {
  const ChartsScreen(this.c, {super.key});
  final SavingsController c;

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> with WidgetsBindingObserver {
  var _period = Period.daily;
  int? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The date may have changed while the app was in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() => _selected = null);
  }

  String _axis(DateTime d) => switch (_period) {
        Period.daily => weekdays[d.weekday - 1],
        Period.weekly => '${d.day}/${d.month}',
        Period.monthly => months[d.month - 1],
      };

  String _name(DateTime d, bool current) => switch (_period) {
        Period.daily => current ? 'Today' : shortDate(d),
        Period.weekly => current ? 'This week so far' : 'Week of ${d.day} ${months[d.month - 1]}',
        Period.monthly => '${_longMonths[d.month - 1]}${current ? ' so far' : ''}',
      };

  Future<void> _editGoal() async {
    final c = widget.c;
    final value = await askNumber(context, 'Goal for each ${_units[_period]} (Rs)', c.goal(_period), maxGoal);
    if (value == null) return;
    try {
      await c.setGoal(_period, value);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save the goal.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: widget.c, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final c = widget.c;
    if (c.loadError != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(c.loadError!)));
    }
    final bars = buildBars(c.entries, _period, c.today);
    final goal = c.goal(_period);
    final s = summarize(bars, _period, goal, c.firstEntryDate, c.today);
    final selected = _selected ?? bars.length - 1;
    final names = [for (var i = 0; i < bars.length; i++) _name(bars[i].start, i == bars.length - 1)];
    final met = s.finished == 0 ? '—' : '${s.met} of ${s.finished}';

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('My savings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final p in Period.values)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: TextButton(
                              key: Key('tab-${p.name}'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(44, 44),
                                backgroundColor: p == _period ? Colors.white : const Color(0xFFE2E8E6),
                                foregroundColor: p == _period ? teal : ink,
                              ),
                              onPressed: () => setState(() {
                                _period = p;
                                _selected = null;
                              }),
                              child: Text(_tabNames[p]!),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_headings[_period]!, style: const TextStyle(color: Colors.white)),
                        Text(
                          rupees(s.total),
                          key: const Key('total'),
                          style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Goal ${rupees(goal)} a ${_units[_period]} · met $met',
                          key: const Key('goalText'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        TextButton(
                          key: const Key('goalButton'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            minimumSize: const Size(44, 44),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: _editGoal,
                          child: const Text('Change goal'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(child: Text(names[selected], key: const Key('selLabel'))),
                              Text(
                                rupees(bars[selected].total),
                                key: const Key('selValue'),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        BarChart(
                          values: [for (final b in bars) b.total],
                          labels: [for (final b in bars) _axis(b.start)],
                          names: names,
                          goal: goal,
                          selected: selected,
                          onSelect: (i) => setState(() => _selected = i),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Tile('Average per ${_units[_period]}', s.average == null ? '—' : rupees(s.average!),
                          const Key('average')),
                      const SizedBox(width: 12),
                      _Tile('Best', rupees(s.best), const Key('best')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => showAddSaving(context, c),
                child: const Text('Add saving'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value, this.valueKey);
  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: muted)),
              Text(value, key: valueKey, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}
