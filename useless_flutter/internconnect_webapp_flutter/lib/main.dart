import 'package:flutter/material.dart';
import 'theme/app_colors.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/about.dart';
import 'pages/contact.dart';
import 'pages/features.dart';
import 'pages/forgot_password.dart';

// New Pages
import 'pages/domain_page.dart';
import 'pages/general_skills_page.dart';
import 'pages/skills_page.dart';
import 'pages/matching_page.dart';
import 'pages/companies_page.dart';
import 'pages/companies_details.dart';

void main() {
  runApp(const InternConnectApp());
}

class InternConnectApp extends StatelessWidget {
  const InternConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InternConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: AppColors.backgroundWhite,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          primary: AppColors.primaryBlue,
          secondary: AppColors.accentOrange,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
        ),
      ),

      // Start from HomePage (change to '/login' if you want login first)
      initialRoute: '/',

      // Static routes that don't need special argument handling
      routes: {
        '/': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/about': (context) => const AboutPage(),
        '/contact': (context) => const ContactPage(),
        '/features': (context) => const FeaturesPage(),
        '/forgot': (context) => const ForgotPasswordPage(),
        '/domain': (context) => const DomainPage(),
        '/matching': (context) => const MatchingPage(),
        '/companies': (context) => const CompaniesPage(),
        // note: /skills and /general_skills handled in onGenerateRoute to preserve settings
      },

      // onGenerateRoute used when we need to pass/forward settings.arguments reliably
      onGenerateRoute: (settings) {
        // Skills page: allows passing either 'domain' (String) or 'domains' (List<String>)
        if (settings.name == '/skills') {
          final args = settings.arguments as Map<String, dynamic>?;
          final domain = args?['domain'] as String?;
          // IMPORTANT: pass settings so ModalRoute.of(context)!.settings.arguments is available
          return MaterialPageRoute(
            builder: (context) => SkillsPage(domain: domain),
            settings: settings,
          );
        }

        // General skills page: expects 'domains' in settings.arguments (reads ModalRoute inside)
        if (settings.name == '/general_skills') {
          return MaterialPageRoute(
            builder: (context) => const GeneralSkillsPage(),
            settings: settings,
          );
        }

        // Company details: expects arguments['company'] as Map<String, dynamic>
        if (settings.name == '/companyDetails') {
          final args = settings.arguments as Map<String, dynamic>?;
          final company = args?['company'] as Map<String, dynamic>?;
          if (company != null) {
            return MaterialPageRoute(
              builder: (context) => CompanyDetailsPage(company: company),
              settings: settings,
            );
          }
        }

        // Fallback: unknown route
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
          settings: settings,
        );
      },
    );
  }
}
