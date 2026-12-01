import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/auth_state.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: const WorkshopHubApp(),
    ),
  );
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
