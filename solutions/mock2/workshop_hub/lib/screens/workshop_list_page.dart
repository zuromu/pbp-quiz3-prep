import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_detail_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/widgets/left_drawer.dart';

const List<String> workshopCategories = [
  'Planting',
  'Composting',
  'Harvesting',
  'Seeds',
];

String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

String formatPrice(double price) =>
    price == 0 ? 'Free' : 'Rp ${price.toStringAsFixed(0)}';

class WorkshopListPage extends StatefulWidget {
  const WorkshopListPage({super.key});

  @override
  State<WorkshopListPage> createState() => _WorkshopListPageState();
}

class _WorkshopListPageState extends State<WorkshopListPage> {
  String? _category; // null means all categories
  late Future<List<Workshop>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchWorkshops(category: _category);
  }

  Future<void> _reload() async {
    final future = ApiService.fetchWorkshops(category: _category);
    setState(() => _future = future);
    await future;
  }

  Future<void> _openDetail(Workshop workshop) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => WorkshopDetailPage(workshop: workshop),
      ),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workshops'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<String?>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('All')),
                ...workshopCategories.map(
                  (c) => DropdownMenuItem<String?>(value: c, child: Text(c)),
                ),
              ],
              onChanged: (value) {
                _category = value;
                _reload();
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Workshop>>(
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
                            'Could not load workshops.\n${snapshot.error}',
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
                final workshops = snapshot.data ?? [];
                if (workshops.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No workshops found.')),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: workshops.length,
                    itemBuilder: (context, index) {
                      final w = workshops[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            w.isOnline ? Icons.videocam : Icons.place,
                            color: Colors.teal,
                          ),
                          title: Text(w.title),
                          subtitle: Text('${w.category} · ${formatDate(w.date)}'),
                          trailing: Text(formatPrice(w.price)),
                          onTap: () => _openDetail(w),
                        ),
                      );
                    },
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
