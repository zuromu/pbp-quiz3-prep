import 'package:material_ui/material_ui.dart';

/// Returns true when the user is logged in, opening [LoginPage] if needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  // TODO C4: if AuthState says we are logged in, return true. Otherwise push
  // LoginPage, wait for the bool it pops with, and return it (false if null).
  return false;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    // TODO C3: log in through AuthState with _username and _password.
    // - success: Navigator.pop(context, true)
    // - ApiException: SnackBar "Login failed (<status code>)."
    // - any other error: SnackBar "Could not reach the server."
    // - always: _isSubmitting back to false.
    // Remember `if (!mounted) return;` after every await.
    debugPrint('$_username $_password');
    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _username = value.trim(),
                // TODO C3: error "Username cannot be empty."
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: (value) => _password = value,
                // TODO C3: error "Password cannot be empty."
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
