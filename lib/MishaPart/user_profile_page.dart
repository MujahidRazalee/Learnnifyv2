import 'package:flutter/material.dart';
import 'tutor_model.dart';
import '../MujaPart/notification_page.dart';
import '../MujaPart/settings_page.dart';
import 'account_details_page.dart';
import 'help_support_page.dart';
import '../BalqisP/login_page.dart';
import '../ZamirPart/forum_page.dart';
import '../ZamirPart/progress_tracking.dart';

class UserProfilePage extends StatefulWidget {
  final User user;
  final VoidCallback? onBack;

  const UserProfilePage({super.key, required this.user, this.onBack});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  // Function to show payment history in a bottom sheet
  void _showPaymentHistory() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ListenableBuilder(
        listenable: widget.user,
        builder: (context, _) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Payment History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: widget.user.bookings.isEmpty
                      ? Center(
                          child: Text(
                            'No payments recorded yet.',
                            style: TextStyle(color: theme.hintColor),
                          ),
                        )
                      : ListView.builder(
                          itemCount: widget.user.bookings.length,
                          itemBuilder: (context, index) {
                            final booking = widget.user.bookings[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.receipt_long,
                                        color: theme.colorScheme.primary),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(booking.subject,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: theme.colorScheme.onSurface)),
                                        Text(booking.tutorName,
                                            style: TextStyle(
                                                color: theme.hintColor,
                                                fontSize: 12)),
                                        Text(booking.date,
                                            style: TextStyle(
                                                color: theme.hintColor,
                                                fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'RM${booking.amount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Confirmation dialog for logging out
  void _showLogoutConfirmation() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out from your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: theme.hintColor)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Yes, Log Out', 
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0.5,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: widget.onBack,
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SettingsPage()));
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.user,
        builder: (context, _) {
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildProfileCard(theme),
                const SizedBox(height: 30),
                _buildMenuSection(theme),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colorScheme.primary, theme.colorScheme.primary.withBlue(150)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(widget.user.profileImage),
          ),
          const SizedBox(height: 16),
          Text(
            widget.user.name,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            widget.user.email,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStat('Classes', '${widget.user.bookings.length}'),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildStat('Total Paid',
                  'RM${widget.user.totalSpent.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildMenuSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildMenuItem(theme, Icons.person_outline, 'Account Details', () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AccountDetailsPage(user: widget.user)));
          }),
          _buildMenuItem(theme,
              Icons.payment_rounded, 'Payments & Invoices', _showPaymentHistory),
          _buildMenuItem(theme, Icons.analytics_outlined, 'Progress Tracking', () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ProgressTrackingPage()));
          }),
          _buildMenuItem(theme, Icons.forum_outlined, 'Discussion Forum', () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ForumPage()));
          }),
          _buildMenuItem(theme, Icons.notifications_none_rounded, 'Notifications', () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => NotificationPage(user: widget.user)));
          }),
          _buildMenuItem(theme, Icons.help_outline_rounded, 'Help & Support', () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const HelpSupportPage()));
          }),
          const SizedBox(height: 20),
          _buildMenuItem(theme, Icons.logout_rounded, 'Log Out', _showLogoutConfirmation,
              isLogout: true),
        ],
      ),
    );
  }

  Widget _buildMenuItem(ThemeData theme, IconData icon, String title, VoidCallback onTap,
      {bool isLogout = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        leading:
            Icon(icon, color: isLogout ? Colors.redAccent : theme.colorScheme.primary),
        title: Text(title,
            style: TextStyle(
                color: isLogout ? Colors.redAccent : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600)),
        trailing: Icon(Icons.chevron_right, size: 20, color: theme.hintColor),
        onTap: onTap,
      ),
    );
  }
}
