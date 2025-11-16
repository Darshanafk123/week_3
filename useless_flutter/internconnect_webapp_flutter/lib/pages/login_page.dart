import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/navbar.dart';
import '../services/api_service.dart';

/// GLOBAL SESSION (store logged in user)
class Session {
  static int? userId;
  static String? email;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: const Navbar(currentPage: 'Login'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: isMobile ? double.infinity : 400,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 25),

                _buildTextField("Email", Icons.email, controller: emailController),
                const SizedBox(height: 15),

                _buildTextField("Password", Icons.lock,
                    obscure: true, controller: passwordController),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/forgot'),
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () async {
                    // show a small loading snackbar to indicate network activity
                    final loading = SnackBar(content: Row(children: const [CircularProgressIndicator(), SizedBox(width:12), Text("Logging in...")]));
                    ScaffoldMessenger.of(context).showSnackBar(loading);

                    final result = await ApiService.loginUser(
                      emailController.text.trim(),
                      passwordController.text.trim(),
                    );

                    // remove loading snackbar
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();

                    if (result["success"] == true) {
                      // Prefer an explicit 'user' object if backend provides it
                      final user = result["user"];
                      if (user != null && user is Map) {
                        Session.userId = (user["id"] is int) ? user["id"] : int.tryParse(user["id"].toString());
                        Session.email = user["email"]?.toString() ?? emailController.text.trim();
                      } else {
                        // fallback to older shape: user_id + use provided email
                        Session.userId = (result["user_id"] is int) ? result["user_id"] : int.tryParse(result["user_id"]?.toString() ?? '');
                        Session.email = emailController.text.trim();
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Login successful")),
                      );

                      // Navigate to domain selection (replace so user can't go back to login)
                      Navigator.pushReplacementNamed(context, '/domain');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result["message"]?.toString() ?? "Login failed")),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 15),

                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  child: const Text(
                    "Don't have an account? Register here",
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon,
      {bool obscure = false, required TextEditingController controller}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
