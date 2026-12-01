import 'package:material_ui/material_ui.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plant Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Keep track of everything you grow.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          // TODO 5: Add three ListTiles: "Home", "Add Plant" and "My Plants".
          // Each one opens its page with Navigator.pushReplacement.
          // (You will need to remove the const before the list above.)
        ],
      ),
    );
  }
}
