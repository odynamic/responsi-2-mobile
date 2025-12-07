import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String appBarName;
  const RegisterScreen({Key? key, required this.appBarName}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  String _name = '', _email = '', _password = '', _passwordConfirm = '';
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final brown = const Color(0xFF8B4513);

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5D7),
      appBar: AppBar(
        backgroundColor: brown,
        elevation: 0,
        title: Text(
          widget.appBarName,
          style: const TextStyle(color: Colors.white), // judul putih
        ),
        iconTheme: const IconThemeData(color: Colors.white), // icon back putih
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: const [
                  Icon(Icons.person_add_alt_1, size: 90, color: Colors.brown),
                  SizedBox(height: 10),
                  Text(
                    "Buat Akun Baru",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Form(
              key: _form,
              child: Column(
                children: [
                  _inputField(
                    label: 'Name',
                    icon: Icons.person,
                    onSaved: (v) => _name = v!.trim(),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 15),
                  _inputField(
                    label: 'Email',
                    icon: Icons.email,
                    onSaved: (v) => _email = v!.trim(),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 15),
                  _inputField(
                    label: 'Password',
                    icon: Icons.lock,
                    obscure: true,
                    onSaved: (v) => _password = v ?? '',
                    validator: (v) => v == null || v.length < 6 ? 'Min 6 chars' : null,
                  ),
                  const SizedBox(height: 15),
                  _inputField(
                    label: 'Confirm Password',
                    icon: Icons.lock_outline,
                    obscure: true,
                    onSaved: (v) => _passwordConfirm = v ?? '',
                    validator: (v) => v == null || v.length < 6 ? 'Min 6 chars' : null,
                  ),
                  const SizedBox(height: 25),
                  _busy
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: brown,
                            side: BorderSide(color: brown, width: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () async {
                            if (!_form.currentState!.validate()) return;
                            _form.currentState!.save();

                            if (_password != _passwordConfirm) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Password tidak sama')),
                              );
                              return;
                            }

                            setState(() => _busy = true);
                            final res = await auth.register(_name, _email, _password, _passwordConfirm);
                            setState(() => _busy = false);

                            if (res['success']) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => HomeScreen(appBarName: widget.appBarName)),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res['message'] ?? 'Register gagal')),
                              );
                            }
                          },
                          child: const Text('Register', style: TextStyle(fontSize: 18)),
                        ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField({
    required String label,
    required IconData icon,
    bool obscure = false,
    required Function(String?) onSaved,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: label,
        prefixIcon: Icon(icon, color: Color(0xFF8B4513)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      obscureText: obscure,
      onSaved: onSaved,
      validator: validator,
    );
  }
}
