import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/navbar.dart';
import '../services/api_service.dart';

class ApplyPage extends StatefulWidget {
  final int internshipId;
  final int userId;
  final String companyName;
  final String position;

  const ApplyPage({
    super.key,
    required this.internshipId,
    required this.userId,
    required this.companyName,
    required this.position,
  });

  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String? _location;
  final _experience = TextEditingController();
  final _portfolio = TextEditingController();

  bool _loading = false;

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final success = await ApiService.applyForInternship({
      "user_id": widget.userId,
      "internship_id": widget.internshipId,
      "name": _name.text,
      "email": _email.text,
      "phone": _phone.text,
      "location": _location,
      "experience": _experience.text,
      "portfolio": _portfolio.text,
    });

    setState(() => _loading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Application submitted successfully!"),
          backgroundColor: AppColors.accentOrange,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: Navbar(currentPage: "Apply"),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: isMobile ? double.infinity : 600,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Apply for ${widget.position}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    "at ${widget.companyName}",
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 30),

                  textField(_name, "Full Name", Icons.person),
                  space(),
                  textField(_email, "Email", Icons.email),
                  space(),
                  textField(_phone, "Phone Number", Icons.phone),
                  space(),

                  dropdown(),
                  space(),

                  textField(_experience, "Experience (Years)", Icons.work),
                  space(),
                  textField(_portfolio, "Portfolio URL (Optional)", Icons.link),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _loading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentOrange,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      minimumSize: const Size(double.infinity, 45),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Submit Application"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  SizedBox space() => const SizedBox(height: 20);

  Widget textField(TextEditingController c, String label, IconData icon) {
    return TextFormField(
      controller: c,
      validator: (v) => v!.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget dropdown() {
    return DropdownButtonFormField<String>(
      value: _location,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.location_on),
        labelText: "Current Location",
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: ["Remote", "Hyderabad", "Chennai", "Bengaluru", "Delhi"]
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => _location = v),
      validator: (v) => v == null ? "Select location" : null,
    );
  }
}
