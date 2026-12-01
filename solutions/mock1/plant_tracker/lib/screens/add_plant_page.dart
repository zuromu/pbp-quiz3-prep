import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/widgets/left_drawer.dart';

class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _categories = ['Vegetable', 'Fruit', 'Herb', 'Flower'];

  String _name = '';
  int _amount = 0;
  String _category = 'Vegetable';
  bool _isIndoor = false;
  String _notes = '';

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Plant saved!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name: $_name'),
              Text('Amount: $_amount'),
              Text('Category: $_category'),
              Text('Indoor: ${_isIndoor ? 'Yes' : 'No'}'),
              Text('Notes: ${_notes.isEmpty ? '-' : _notes}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _formKey.currentState!.reset();
              setState(() {
                _category = 'Vegetable';
                _isIndoor = false;
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Plant'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Example: Tomato',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _name = value.trim()),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name cannot be empty.';
                  }
                  if (value.trim().length > 50) {
                    return 'Name must be at most 50 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'How many plants?',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) =>
                    setState(() => _amount = int.tryParse(value) ?? 0),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  if (amount == null) return 'Enter a whole number.';
                  if (amount < 1) return 'Amount must be at least 1.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 4),
              CheckboxListTile(
                title: const Text('Grown indoors'),
                value: _isIndoor,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) =>
                    setState(() => _isIndoor = value ?? false),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) => setState(() => _notes = value.trim()),
                validator: (value) {
                  if (value != null && value.length > 200) {
                    return 'Notes must be at most 200 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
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
