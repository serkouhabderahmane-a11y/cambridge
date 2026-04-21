import 'package:flutter/material.dart';
import '../../../core/color_constants.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  static const routeName = "/Security-Screen";

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF4F5F7);
    final cardColor = isDark ? Colors.grey[850] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0.5,
        title: Text("Security and Confidentiality", style: TextStyle(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _buildSection(
            title: "Your Data Protection",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            items: [
              _buildInfoTile(
                icon: Icons.lock_outline,
                title: "Data Encryption",
                subtitle: "All your personal data is encrypted using industry-standard protocols",
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.privacy_tip_outlined,
                title: "Privacy Policy",
                subtitle: "We never share your personal information with third parties",
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.verified_user_outlined,
                title: "Account Security",
                subtitle: "Your account is protected with secure authentication",
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: "Security Features",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            items: [
              _buildInfoTile(
                icon: Icons.password_outlined,
                title: "Change Password",
                subtitle: "Update your password regularly for better security",
                onTap: () => _showChangePasswordDialog(context),
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.security_outlined,
                title: "Two-Factor Authentication",
                subtitle: "Add an extra layer of security to your account",
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeColor: ColorConstants().primaryColor,
                ),
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.devices_outlined,
                title: "Active Sessions",
                subtitle: "Manage devices logged into your account",
                onTap: () {},
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: "Confidentiality",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            items: [
              _buildInfoTile(
                icon: Icons.visibility_off_outlined,
                title: "Profile Visibility",
                subtitle: "Control who can see your profile information",
                onTap: () {},
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.share_outlined,
                title: "Data Sharing Preferences",
                subtitle: "Manage how your data is used and shared",
                onTap: () {},
                isDark: isDark,
              ),
              _buildInfoTile(
                icon: Icons.delete_outline,
                title: "Delete Account",
                subtitle: "Permanently delete your account and data",
                onTap: () => _showDeleteAccountDialog(context),
                isDestructive: true,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
    required bool isDark,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDestructive
              ? Colors.red.withValues(alpha: 0.1)
              : ColorConstants().primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : ColorConstants().primaryColor,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : (isDark ? Colors.white : Colors.black87),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]),
      ),
      trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right, color: isDark ? Colors.grey[400] : Colors.grey) : null),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: const Text("This feature will redirect you to change your password."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Password change feature coming soon")),
              );
            },
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Account"),
        content: const Text("Are you sure you want to delete your account? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Account deletion request submitted")),
              );
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
