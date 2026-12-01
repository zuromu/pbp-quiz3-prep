import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

class WorkshopDetailPage extends StatelessWidget {
  const WorkshopDetailPage({super.key, required this.workshop});

  final Workshop workshop;

  Future<void> _delete(BuildContext context) async {
    // TODO E3: ask "Delete this workshop?" in an AlertDialog with "Cancel"
    // and "Delete". On Delete, call ApiService.deleteWorkshop with the token.
    // - success: SnackBar "Workshop deleted." and pop this page with true
    // - ApiException: SnackBar "Could not delete (<status code>)."
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO E2: true only when logged in AND the username is workshop.host.
    const isHost = false;

    return Scaffold(
      appBar: AppBar(
        title: Text(workshop.title),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Card(
            child: Column(
              children: [
                _row(Icons.category, 'Category', workshop.category),
                _row(Icons.calendar_today, 'Date', formatDate(workshop.date)),
                _row(Icons.payments, 'Price', formatPrice(workshop.price)),
                _row(Icons.people, 'Capacity', '${workshop.capacity} people'),
                _row(
                  workshop.isOnline ? Icons.videocam : Icons.place,
                  'Where',
                  workshop.isOnline ? 'Online' : 'In person',
                ),
                _row(Icons.person, 'Host', workshop.host),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              workshop.description.isEmpty
                  ? 'No description.'
                  : workshop.description,
            ),
          ),
          if (isHost)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
              ),
            ),
        ],
      ),
    );
  }
}
