import 'package:material_ui/material_ui.dart';

class PlantListPage extends StatefulWidget {
  const PlantListPage({super.key});

  @override
  State<PlantListPage> createState() => _PlantListPageState();
}

class _PlantListPageState extends State<PlantListPage> {
  // TODO 9: keep a Future<List<Plant>> here and start it in initState.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plants'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
      // TODO 9: replace the body with a FutureBuilder that shows:
      // - a CircularProgressIndicator while loading,
      // - the error and a "Retry" button when it fails,
      // - "No plants yet." when the list is empty,
      // - otherwise a ListView.builder of Cards with a ListTile per plant
      //   (name as title, category and planted date as subtitle,
      //   "x<amount>" as trailing).
      body: const Center(child: Text('TODO 9')),
    );
  }
}
