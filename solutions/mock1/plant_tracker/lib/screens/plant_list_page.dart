import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/models/plant.dart';
import 'package:plant_tracker/services/api_service.dart';
import 'package:plant_tracker/widgets/left_drawer.dart';

class PlantListPage extends StatefulWidget {
  const PlantListPage({super.key});

  @override
  State<PlantListPage> createState() => _PlantListPageState();
}

class _PlantListPageState extends State<PlantListPage> {
  late Future<List<Plant>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchPlants();
  }

  void _reload() {
    setState(() {
      _future = ApiService.fetchPlants();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plants'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Plant>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load plants.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final plants = snapshot.data ?? [];
          if (plants.isEmpty) {
            return const Center(child: Text('No plants yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: plants.length,
            itemBuilder: (context, index) {
              final plant = plants[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    plant.isIndoor ? Icons.home : Icons.wb_sunny,
                    color: Colors.green,
                  ),
                  title: Text(plant.name),
                  subtitle: Text(
                    '${plant.category} · planted '
                    '${plant.plantedOn.toIso8601String().substring(0, 10)}',
                  ),
                  trailing: Text(
                    'x${plant.amount}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
