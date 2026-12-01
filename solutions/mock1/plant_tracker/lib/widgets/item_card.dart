import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/screens/add_plant_page.dart';
import 'package:plant_tracker/screens/plant_list_page.dart';

class MenuItem {
  final String name;
  final IconData icon;
  final Color color;

  const MenuItem(this.name, this.icon, this.color);
}

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('You pressed the ${item.name} button!')),
            );

          if (item.name == 'Add Plant') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddPlantPage()),
            );
          } else if (item.name == 'My Plants') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PlantListPage()),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: Colors.white, size: 32),
              const SizedBox(height: 6),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
