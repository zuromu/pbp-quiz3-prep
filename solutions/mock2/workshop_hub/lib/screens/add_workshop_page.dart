import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/login_page.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/services/auth_state.dart';
import 'package:workshop_hub/widgets/left_drawer.dart';

class AddWorkshopPage extends StatefulWidget {
  const AddWorkshopPage({super.key});

  @override
  State<AddWorkshopPage> createState() => _AddWorkshopPageState();
}

class _AddWorkshopPageState extends State<AddWorkshopPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = workshopCategories.first;
  double _price = 0;
  int _capacity = 0;
  DateTime? _date;
  bool _isOnline = false;
  String _description = '';
  bool _isSubmitting = false;

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Turns {"capacity": ["Capacity must be ..."]} into one readable line.
  String _serverErrors(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data.values
          .map((v) => v is List ? v.join(' ') : v.toString())
          .join(' ');
    } catch (_) {
      return body;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      _showMessage('Please pick a date.');
      return;
    }

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    setState(() => _isSubmitting = true);
    final workshop = Workshop(
      title: _title,
      category: _category,
      price: _price,
      date: _date!,
      capacity: _capacity,
      isOnline: _isOnline,
      description: _description,
    );

    try {
      await ApiService.createWorkshop(
        workshop,
        context.read<AuthState>().token!,
      );
      if (!mounted) return;
      _showMessage('Workshop created!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WorkshopListPage()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        context.read<AuthState>().logout();
        _showMessage('Your login expired. Please log in again.');
      } else {
        _showMessage('Could not save: ${_serverErrors(e.body)}');
      }
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Workshop'),
        backgroundColor: Colors.teal,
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
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _title = value.trim(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title cannot be empty.';
                  }
                  if (value.trim().length > 80) {
                    return 'Title must be at most 80 characters.';
                  }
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
                items: workshopCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Price (Rp)',
                  hintText: '0 for a free workshop',
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) => _price = double.tryParse(value) ?? 0,
                validator: (value) {
                  final price = double.tryParse(value ?? '');
                  if (price == null || price < 0) {
                    return 'Enter a valid price.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => _capacity = int.tryParse(value) ?? 0,
                validator: (value) {
                  final capacity = int.tryParse(value ?? '');
                  if (capacity == null || capacity < 1 || capacity > 100) {
                    return 'Capacity must be between 1 and 100.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _date == null
                          ? 'No date chosen'
                          : 'Date: ${formatDate(_date!)}',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Pick date'),
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Online workshop'),
                value: _isOnline,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) => setState(() => _isOnline = value),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) => _description = value.trim(),
                validator: (value) => (value != null && value.length > 200)
                    ? 'Description must be at most 200 characters.'
                    : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isSubmitting ? null : _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
