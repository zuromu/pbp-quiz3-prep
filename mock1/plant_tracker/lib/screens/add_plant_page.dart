import 'package:material_ui/material_ui.dart';

class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  // TODO 3: add a GlobalKey<FormState> and give it to the Form below.

  final List<String> _categories = ['Vegetable', 'Fruit', 'Herb', 'Flower'];

  String _name = '';
  int _amount = 0;
  String _category = 'Vegetable';
  bool _isIndoor = false;
  String _notes = '';

  void _save() {
    // TODO 4: validate the form. If it is valid, show an AlertDialog
    // titled "Plant saved!" listing every value, with an OK button that
    // closes the dialog and resets the form.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Plant'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
      body: Form(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TODO 3: the five inputs from the soal, in this order:
              // Name, Amount, Category (dropdown), Grown indoors (checkbox),
              // Notes (optional). Use the state variables above.
              Text('$_name $_amount $_category $_isIndoor $_notes'),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
