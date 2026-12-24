import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../models.dart';
import '../state/savings_controller.dart';
import 'add_saving_sheet.dart';

const _tabNames = {Period.daily: 'Daily', Period.weekly: 'Weekly', Period.monthly: 'Monthly'};

class HistoryScreen extends StatelessWidget {
  const HistoryScreen(this.c, {super.key});
  final SavingsController c;

  Future<void> _delete(BuildContext context, Entry e) async {
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this saving?'),
        content: Text('${rupees(e.amount)} on ${shortDate(e.date)} ${e.date.year}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await c.deleteEntry(e.id);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not delete. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: c, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    if (c.loadError != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(c.loadError!)));
    }
    final entries = c.entries;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('History', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          ),
          Expanded(
            child: entries.isEmpty
                ? const Center(child: Text('No savings yet'))
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      final box = e.box;
                      final source = box == null ? '' : ' · ${_tabNames[box.tab]} box ${box.number}';
                      return ListTile(
                        title: Text(rupees(e.amount)),
                        subtitle: Text('${shortDate(e.date)} ${e.date.year}$source'),
                        trailing: IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(context, e),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
