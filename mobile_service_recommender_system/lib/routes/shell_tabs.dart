import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_categories_screen.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_complaints_screen.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_dashboard_screen.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_reports_screen.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_users_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/artisan_home_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/artisan_jobs_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/artisan_profile_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/artisan_requests_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/client_bookings_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/client_home_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/client_profile_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/chat_list_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/settings_screen.dart';

class ClientHomeTab extends StatelessWidget {
  const ClientHomeTab({super.key});

  @override
  Widget build(BuildContext context) => const ClientHomeScreen();
}

class ClientBookingsTab extends StatelessWidget {
  const ClientBookingsTab({super.key});

  @override
  Widget build(BuildContext context) => const ClientBookingsScreen();
}

class ClientProfileTab extends StatelessWidget {
  const ClientProfileTab({super.key});

  @override
  Widget build(BuildContext context) => const ClientProfileScreen();
}

class ArtisanDashboardTab extends StatelessWidget {
  const ArtisanDashboardTab({super.key});

  @override
  Widget build(BuildContext context) => const ArtisanHomeScreen();
}

class ArtisanRequestsTab extends StatelessWidget {
  const ArtisanRequestsTab({super.key});

  @override
  Widget build(BuildContext context) => const ArtisanRequestsScreen();
}

class ArtisanJobsTab extends StatelessWidget {
  const ArtisanJobsTab({super.key});

  @override
  Widget build(BuildContext context) => const ArtisanJobsScreen();
}

class ArtisanServicesTab extends StatelessWidget {
  const ArtisanServicesTab({super.key});

  @override
  Widget build(BuildContext context) => const ArtisanRequestsScreen();
}

class ArtisanProfileTab extends StatelessWidget {
  const ArtisanProfileTab({super.key});

  @override
  Widget build(BuildContext context) => const ArtisanProfileScreen();
}

class AdminOverviewTab extends StatelessWidget {
  const AdminOverviewTab({super.key});

  @override
  Widget build(BuildContext context) => const AdminDashboardScreen();
}

class AdminUsersTab extends StatelessWidget {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context) => const AdminUsersScreen();
}

class AdminCategoriesTab extends StatelessWidget {
  const AdminCategoriesTab({super.key});

  @override
  Widget build(BuildContext context) => const AdminCategoriesScreen();
}

class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});

  @override
  Widget build(BuildContext context) => const AdminReportsScreen();
}

class AdminComplaintsTab extends StatelessWidget {
  const AdminComplaintsTab({super.key});

  @override
  Widget build(BuildContext context) => const AdminComplaintsScreen();
}

class AdminSettingsTab extends StatelessWidget {
  const AdminSettingsTab({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScreen();
}

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) => const ChatListScreen();
}
