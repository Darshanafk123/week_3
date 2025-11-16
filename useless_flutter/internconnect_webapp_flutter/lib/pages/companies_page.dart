// lib/pages/companies_page.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/navbar.dart';
import '../services/api_service.dart';

class CompaniesPage extends StatefulWidget {
  const CompaniesPage({super.key});

  @override
  State<CompaniesPage> createState() => _CompaniesPageState();
}

class _CompaniesPageState extends State<CompaniesPage> {
  // Data from previous pages
  List<String> domains = [];
  Map<String, String> selectedSkills = {}; // skill -> level
  List<String> generalSkills = [];

  // UI & pagination state
  List<Map<String, dynamic>> internships = [];
  bool loading = false;
  bool loadingMore = false;
  int page = 1;
  final int pageSize = 10;
  int totalCount = 0;

  // Filters UI state
  String? selectedCity; // e.g., "Bangalore"
  String paidFilter = "All"; // All / Paid / Unpaid
  String? modeFilter; // Online / Offline / Hybrid or null

  // Cities sample list (you can fetch dynamically from backend later)
  final List<String> cities = [
    "All",
    "Bangalore",
    "Hyderabad",
    "Pune",
    "Mumbai",
    "Delhi",
    "Chennai",
    "Kolkata",
    "Gurugram",
    "Noida",
    "Remote"
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    domains = (args?['domains'] as List?)?.cast<String>() ?? [];
    selectedSkills = (args?['selectedSkills'] as Map?)?.cast<String, String>() ?? {};
    generalSkills = (args?['generalSkills'] as List?)?.cast<String>() ?? [];

    // If user came here with empty filters, still fetch to show general internships
    _fetchResults(reset: true);
  }

  Map<String, dynamic> _buildFilterPayload({int page = 1}) {
    // Use full lists: domains and skills (both selected + general)
    final List<String> domainsList = List<String>.from(domains);
    final List<String> skillsList = [
      ...selectedSkills.keys.toList(),
      ...generalSkills.where((s) => !selectedSkills.containsKey(s))
    ];

    return {
      // backend list-aware: pass arrays
      "domain": domainsList.isNotEmpty ? domainsList : null,
      "skill": skillsList.isNotEmpty ? skillsList : null,
      "location": (selectedCity != null && selectedCity != "All") ? selectedCity : null,
      "mode": modeFilter,
      "paid": paidFilter == "Paid" ? "Yes" : (paidFilter == "Unpaid" ? "No" : null),
      "page": page,
      "page_size": pageSize,
    };
  }

  Future<void> _fetchResults({bool reset = false}) async {
    if (loading || loadingMore) return;

    setState(() {
      if (reset) {
        loading = true;
        page = 1;
      } else {
        loadingMore = true;
      }
    });

    try {
      final payload = _buildFilterPayload(page: page);
      final res = await ApiService.searchInternships(payload);

      if (res['success'] == true) {
        final results = (res['results'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        final total = res['count'] ?? (results.length + ((page - 1) * pageSize));

        setState(() {
          totalCount = total;
          if (reset) {
            internships = results;
          } else {
            internships.addAll(results);
          }
        });
      } else {
        final msg = res['message'] ?? "Failed to load";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() {
        loading = false;
        loadingMore = false;
      });
    }
  }

  bool get hasMore => internships.length < totalCount;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: const Navbar(currentPage: 'Companies'),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Opportunities matching your choices",
                  style: TextStyle(fontSize: isMobile ? 20 : 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Showing internships based on selected domain & skills. Use filters to narrow results.",
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),

                // Filters row
                _buildFilters(),

                const SizedBox(height: 18),

                // Results / loading indicator
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : internships.isEmpty
                          ? Center(child: Text("No internships found.", style: TextStyle(color: AppColors.textSecondary)))
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final crossAxisCount = isMobile ? 1 : (constraints.maxWidth ~/ 360).clamp(1, 3);
                                return GridView.builder(
                                  itemCount: internships.length,
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    childAspectRatio: 3 / 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemBuilder: (context, idx) {
                                    final item = internships[idx];
                                    return InternshipCard(
                                      internship: item,
                                      isMobile: isMobile,
                                      onTap: () {
                                        Navigator.pushNamed(context, '/companyDetails', arguments: {'company': item});
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                ),

                const SizedBox(height: 10),

                // Next / Load more
                if (!loading && hasMore)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          page += 1;
                        });
                        _fetchResults(reset: false);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                      child: loadingMore
                          ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text("Next"),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  "Showing ${internships.length} of $totalCount results",
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _footer(),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // city dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderColor),
            color: AppColors.lightGray,
          ),
          child: DropdownButton<String>(
            value: selectedCity ?? "All",
            items: cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) {
              setState(() {
                selectedCity = v;
                _fetchOnFilterChange();
              });
            },
            underline: const SizedBox(),
          ),
        ),

        // Paid filter chips
        ToggleButtons(
          isSelected: [paidFilter == "All", paidFilter == "Paid", paidFilter == "Unpaid"],
          onPressed: (i) {
            setState(() {
              paidFilter = (i == 0) ? "All" : (i == 1 ? "Paid" : "Unpaid");
              _fetchOnFilterChange();
            });
          },
          borderRadius: BorderRadius.circular(8),
          children: const [
            Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text("All")),
            Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text("Paid")),
            Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text("Unpaid")),
          ],
        ),

        // Mode filter chips
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _modeChip("Online"),
            const SizedBox(width: 6),
            _modeChip("Offline"),
            const SizedBox(width: 6),
            _modeChip("Hybrid"),
          ],
        ),

        // Clear filters button
        TextButton(
          onPressed: () {
            setState(() {
              selectedCity = "All";
              paidFilter = "All";
              modeFilter = null;
              _fetchOnFilterChange();
            });
          },
          child: const Text("Clear filters"),
        )
      ],
    );
  }

  void _fetchOnFilterChange() {
    setState(() {
      page = 1;
      internships = [];
      totalCount = 0;
    });
    _fetchResults(reset: true);
  }

  Widget _modeChip(String label) {
    final selected = (modeFilter == label);
    return GestureDetector(
      onTap: () {
        setState(() {
          modeFilter = selected ? null : label;
          _fetchOnFilterChange();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.lightGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? Colors.white : AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _footer() {
    return Container(
      color: AppColors.footerBlue,
      padding: const EdgeInsets.all(16),
      child: const Text(
        '© 2025 InternConnect. All rights reserved.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textWhite),
      ),
    );
  }
}

class InternshipCard extends StatelessWidget {
  final Map<String, dynamic> internship;
  final bool isMobile;
  final VoidCallback? onTap;

  const InternshipCard({
    super.key,
    required this.internship,
    required this.isMobile,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = internship['name'] ?? internship['company_name'] ?? "Company";
    final role = internship['role'] ?? "Intern";
    final city = internship['location'] ?? "Remote";
    final mode = internship['mode'] ?? "Online";
    final duration = internship['duration'] ?? "";
    final stipend = (internship['stipend'] != null && internship['stipend'].toString().isNotEmpty)
        ? internship['stipend'].toString()
        : ((internship['paid'] == true || internship['paid'] == "Yes") ? "Paid" : "Unpaid");

    final skillsRaw = internship['skills'] ?? "";
    final skills = skillsRaw is String
        ? (skillsRaw.split(",").map((s) => s.trim()).toList())
        : (skillsRaw as List<dynamic>).cast<String>();

    final matchScore = internship['match_score'] ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.transparent),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top row
            Row(
              children: [
                // short square for logo / initials
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name.split(" ").map((p) => p.isNotEmpty ? p[0] : "").take(2).join(),
                    style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(role, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text("$name • $city", style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(children: [
                        _metaChip(duration),
                        const SizedBox(width: 8),
                        _metaChip(mode),
                        const SizedBox(width: 8),
                        _metaChip(stipend),
                      ]),
                    ],
                  ),
                ),
                // match score badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.primaryBlue),
                      const SizedBox(width: 6),
                      Text("Score: $matchScore", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // skills chips
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: skills
                  .take(6)
                  .map((s) => Chip(label: Text(s, style: const TextStyle(color: Colors.white, fontSize: 12)), backgroundColor: AppColors.primaryBlue))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    );
  }
}
