import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  final String appBarName;
  const LoginScreen({Key? key, required this.appBarName}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';
  bool _busy = false;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final brown = const Color(0xFF8B4513);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E8),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.book, size: 90, color: Color(0xFF8B4513)),
              const SizedBox(height: 12),
              Text(
                "Inventaris Buku DyahMart",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: brown),
              ),
              const SizedBox(height: 30),

              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          decoration: InputDecoration(
                            labelText: "Email",
                            prefixIcon: const Icon(Icons.email),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onSaved: (v) => _email = v!.trim(),
                          validator: (v) => (v == null || v.isEmpty) ? "Email wajib diisi" : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          obscureText: !_showPassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            prefixIcon: const Icon(Icons.lock),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            suffixIcon: IconButton(
                              icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                              onPressed: () => setState(() => _showPassword = !_showPassword),
                            ),
                          ),
                          onSaved: (v) => _password = v ?? '',
                          validator: (v) => (v == null || v.isEmpty) ? "Password wajib diisi" : null,
                        ),
                        const SizedBox(height: 24),

                        _busy
                            ? const CircularProgressIndicator(color: Colors.brown)
                            : SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: brown,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: () async {
                                    if (!_formKey.currentState!.validate()) return;
                                    _formKey.currentState!.save();
                                    setState(() => _busy = true);

                                    final res = await auth.login(_email, _password);
                                    setState(() => _busy = false);

                                    if (res['success']) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => HomeScreen(appBarName: widget.appBarName),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(res['message'] ?? "Login gagal")),
                                      );
                                    }
                                  },
                                  child: const Text("Login", style: TextStyle(fontSize: 18, color: Colors.white)),
                                ),
                              ),

                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RegisterScreen(appBarName: widget.appBarName),
                              ),
                            );
                          },
                          child: Text("Belum punya akun? Register", style: TextStyle(color: brown)),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}