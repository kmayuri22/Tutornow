import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../shared/components.dart';
import 'tutor_verification_list.dart';
import 'analytics_view.dart';
import '../auth/login_view.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);

    if (auth.currentUser == null) {
      return const LoginView();
    }

    final pages = [
      _buildHome(context, auth),
      const TutorVerificationList(),
      const AnalyticsView(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), selectedIcon: Icon(Icons.admin_panel_settings), label: 'Control Panel'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), selectedIcon: Icon(Icons.fact_check), label: 'Verifications'),
          NavigationDestination(icon: Icon(Icons.bar_chart), selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildHome(BuildContext context, AuthProvider auth) {
    final theme = Theme.of(context);
    final user = auth.currentUser!;
    final FirestoreService firestoreService = FirestoreService();

    return SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: firestoreService.getAdminAnalytics(),
        builder: (context, snapshot) {
          final stats = snapshot.data ?? {
            'totalStudents': 0,
            'totalTutors': 0,
            'pendingTutors': 0,
            'totalBookings': 0,
            'totalRevenue': 0.0,
          };

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Greeting
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('System Operations', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('Admin: ${user.name}', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.shield, color: Colors.white),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // Overview grid cards
              Text('Platform Metrics', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _buildStatCard(context, 'Total Students', stats['totalStudents'].toString(), Icons.people, Colors.blue),
                  _buildStatCard(context, 'Total Tutors', stats['totalTutors'].toString(), Icons.school, Colors.violet),
                  _buildStatCard(context, 'Total Bookings', stats['totalBookings'].toString(), Icons.calendar_today, Colors.orange),
                  _buildStatCard(context, 'Total Revenue', '\$${(stats['totalRevenue'] as double).toStringAsFixed(0)}', Icons.monetization_on, Colors.green),
                ],
              ),
              const SizedBox(height: 24),

              // Pending verifications alert
              if (stats['pendingTutors'] > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GlassCard(
                    gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.1), Colors.orange.withOpacity(0.05)]),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notification_important, color: Colors.orange),
                            const SizedBox(width: 10),
                            Text(
                              '${stats['pendingTutors']} Tutors await verification',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => setState(() => _currentIndex = 1),
                          child: const Text('Review', style: TextStyle(fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                ),

              // Action List
              Text('Operational Actions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.manage_accounts, color: Colors.indigo),
                      title: const Text('Manage User Database'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey.withOpacity(0.15)),
                    ListTile(
                      leading: const Icon(Icons.payment_outlined, color: Colors.indigo),
                      title: const Text('Transaction Settlements'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey.withOpacity(0.15)),
                    ListTile(
                      leading: const Icon(Icons.gavel_outlined, color: Colors.indigo),
                      title: const Text('Disputes & Resolutions'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Logout Button
              OutlinedButton.icon(
                onPressed: () async {
                  await auth.signOut();
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Sign Out Admin Console', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.black)),
            ],
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
