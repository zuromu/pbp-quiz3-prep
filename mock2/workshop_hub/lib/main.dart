import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

void main() {
  // TODO C2: wrap the app in a ChangeNotifierProvider that creates AuthState,
  // so every page can use context.read<AuthState>() / context.watch<AuthState>().
  runApp(const WorkshopHubApp());
}

class WorkshopHubApp extends StatelessWidget {
  const WorkshopHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workshop Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const WorkshopListPage(),
    );
  }
}
