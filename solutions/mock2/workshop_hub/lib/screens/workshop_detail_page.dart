import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/services/auth_state.dart';

class WorkshopDetailPage extends StatelessWidget {
  const WorkshopDetailPage({super.key, required this.workshop});

  final Workshop workshop;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this workshop?'),
        content: Text('"${workshop.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService.deleteWorkshop(
        workshop.id!,
        context.read<AuthState>().token!,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Workshop deleted.')),
      );
      if (context.mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not delete (${e.statusCode}).')),
      );
    }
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
    final auth = context.watch<AuthState>();
    final isHost = auth.isLoggedIn && auth.username == workshop.host;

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
