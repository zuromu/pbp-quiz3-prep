import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workshop Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                // TODO G1: show "Logged in as <username>" or "Not logged in".
                Text('Not logged in', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Workshops'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const WorkshopListPage()),
              );
            },
          ),
          // TODO G1: "Add Workshop" (pushReplacement to AddWorkshopPage).
          // TODO G1: "Login" when logged out (close the drawer, then push
          // LoginPage) or "Logout" when logged in (log out, close the drawer,
          // SnackBar "Logged out.").
        ],
      ),
    );
  }
}
