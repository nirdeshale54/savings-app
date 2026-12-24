import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'state/savings_controller.dart';
import 'ui/box_screen.dart';
import 'ui/charts_screen.dart';
import 'ui/history_screen.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SavingsController(PrefsStore())..load();
  runApp(MaterialApp(title: 'Savings', theme: appTheme(), home: Home(controller)));
}

class Home extends StatefulWidget {
  const Home(this.c, {super.key});
  final SavingsController c;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.c,
        builder: (context, _) {
          final c = widget.c;
          if (!c.loaded) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return Scaffold(
            // Keeps each screen's selected tab while switching.
            body: IndexedStack(index: _tab, children: [ChartsScreen(c), BoxScreen(c), HistoryScreen(c)]),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Charts'),
                NavigationDestination(icon: Icon(Icons.grid_view), label: 'Box chart'),
                NavigationDestination(icon: Icon(Icons.history), label: 'History'),
              ],
            ),
          );
        },
      );
}
