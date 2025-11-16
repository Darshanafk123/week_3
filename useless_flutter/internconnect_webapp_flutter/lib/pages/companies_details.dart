import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CompanyDetailsPage extends StatelessWidget {
  final Map<String, dynamic> company;

  const CompanyDetailsPage({super.key, required this.company});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    // Parse lists safely
    List<String> skills = _safeList(company['skills']);
    List<String> domains = _safeList(company['domains']);

    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        title: const Text("Internship Details", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Flex(
              direction: isMobile ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEFT SECTION
                Container(
                  width: isMobile ? double.infinity : 360,
                  margin: EdgeInsets.only(bottom: isMobile ? 20 : 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.40),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // LOGO
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          company['name']?[0] ?? "C",
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        company['role'] ?? "Role Not Available",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "${company['name']} • ${company['location']}",
                        style: TextStyle(color: AppColors.textSecondary),
                      ),

                      const SizedBox(height: 15),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _chip(company['duration']),
                          _chip(company['mode']),
                          _chip(company['paid'] == "1" ? "Paid" : "Unpaid"),
                          _chip(company['stipend']),
                        ],
                      ),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "Apply Now",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20, height: 20),

                // RIGHT SECTION
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _section("About Company", company['name']),
                        _listSection("Domains", domains),
                        _listSection("Required Skills", skills),
                        _section("Prerequisites", company['prerequisites']),
                        _section("Stipend", company['stipend']),
                        _section("Additional Info", company['other']),
                      ],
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

  // Convert comma string ➜ list
  List<String> _safeList(dynamic val) {
    if (val == null) return [];
    if (val is List) return val.cast<String>();
    return val.toString().split(",").map((e) => e.trim()).toList();
  }

  Widget _chip(dynamic text) {
    if (text == null || text.toString().trim().isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text.toString(),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _section(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.accentOrange,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 6),
          Text(
            value?.toString() ?? "Not available",
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _listSection(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.accentOrange,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items.map((e) {
              return Text("• $e",
                  style: TextStyle(color: AppColors.textSecondary, height: 1.4));
            }).toList(),
          ),
        ],
      ),
    );
  }
}
