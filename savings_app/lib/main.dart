import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'state/savings_controller.dart';
import 'ui/charts_screen.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SavingsController(PrefsStore())..load();
  runApp(MaterialApp(title: 'Savings', theme: appTheme(), home: Home(controller)));
}

class Home extends StatelessWidget {
  const Home(this.c, {super.key});
  final SavingsController c;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: c,
        builder: (context, _) => Scaffold(
          body: c.loaded ? ChartsScreen(c) : const Center(child: CircularProgressIndicator()),
        ),
      );
}
