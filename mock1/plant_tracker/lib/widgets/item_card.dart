import 'package:material_ui/material_ui.dart';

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
      // TODO 2: use the item's own color as the background.
      color: Colors.grey,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // TODO 2: show a SnackBar "You pressed the <name> button!".
          // TODO 6: "Add Plant" opens AddPlantPage and "My Plants" opens
          // PlantListPage with Navigator.push (so Back returns home).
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
