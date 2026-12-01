import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/widgets/left_drawer.dart';

const List<String> workshopCategories = [
  'Planting',
  'Composting',
  'Harvesting',
  'Seeds',
];

String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

// TODO D1: "Free" when the price is 0, otherwise "Rp <price>" with no
// decimals, for example "Rp 25000".
String formatPrice(double price) => '$price';

class WorkshopListPage extends StatefulWidget {
  const WorkshopListPage({super.key});

  @override
  State<WorkshopListPage> createState() => _WorkshopListPageState();
}

class _WorkshopListPageState extends State<WorkshopListPage> {
  // TODO D2: the chosen category (null = all) and a Future<List<Workshop>>
  // started in initState.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workshops'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      // TODO D3: a Column with
      // 1. a "Category" dropdown with "All" plus workshopCategories; changing
      //    it loads the list again for that category,
      // 2. an Expanded FutureBuilder: spinner while loading, the error and a
      //    "Retry" button on error, "No workshops found." when empty,
      //    otherwise a ListView.builder of Cards (ListTile: title, subtitle
      //    "<category> · <YYYY-MM-DD>", trailing formatPrice). Pull down to
      //    refresh with a RefreshIndicator.
      // TODO E1: tapping a card pushes WorkshopDetailPage(workshop: ...) and
      // reloads the list when the page pops with true.
      body: const Center(child: Text('TODO D3')),
    );
  }
}
