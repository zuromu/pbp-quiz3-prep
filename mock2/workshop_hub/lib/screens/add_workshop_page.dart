import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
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

  // TODO F2: open showDatePicker (today up to 2 years ahead) and keep the
  // picked date in _date.
  Future<void> _pickDate() async {}

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // TODO F3, in this order:
    // 1. no date picked: SnackBar "Please pick a date." and stop.
    // 2. await ensureLoggedIn(context); stop when it returns false.
    // 3. build a Workshop from the state variables and call
    //    ApiService.createWorkshop with the token from AuthState.
    // 4. success: SnackBar "Workshop created!" and pushReplacement to
    //    WorkshopListPage.
    // 5. ApiException 401: log out, SnackBar "Your login expired. Please log
    //    in again." Other ApiException: SnackBar "Could not save: <errors>"
    //    using the error messages from the JSON body.
    // Keep the Save button disabled while _isSubmitting is true.
    debugPrint('$_title $_category $_price $_capacity $_date $_isOnline '
        '$_description $_isSubmitting');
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
              // TODO F1: the inputs from the soal table, in this order:
              // Title, Category, Price (Rp), Capacity, date row with a
              // "Pick date" button (calls _pickDate), "Online workshop" switch,
              // Description (optional).
              TextButton(onPressed: _pickDate, child: const Text('Pick date')),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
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
