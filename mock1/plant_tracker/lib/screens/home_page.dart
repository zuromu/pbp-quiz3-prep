import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/widgets/item_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // TODO 1: three menu items, each with a DIFFERENT color:
  // "My Plants", "Add Plant" and "Logout".
  static const List<MenuItem> items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Tracker'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('What do you want to do today?'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // TODO 1: show the items in a GridView with 3 columns, one
            // ItemCard per item. It sits inside a Column, so it needs
            // shrinkWrap: true.
          ],
        ),
      ),
    );
  }
}
