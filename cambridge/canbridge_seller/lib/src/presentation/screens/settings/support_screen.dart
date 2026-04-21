import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/color_constants.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const routeName = "/Support-Screen";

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
        title: Text("Support", style: TextStyle(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _buildContactOption(
            context,
            icon: Icons.phone_outlined,
            title: "Call Us",
            subtitle: "Mon-Fri, 9AM-6PM",
            onTap: () => _makePhoneCall('+639983225273'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          const SizedBox(height: 12),
          _buildContactOption(
            context,
            icon: Icons.email_outlined,
            title: "Email Support",
            subtitle: "support@canbridge.com",
            onTap: () => _sendEmail('support@canbridge.com'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          const SizedBox(height: 12),
          _buildContactOption(
            context,
            icon: Icons.chat_outlined,
            title: "Live Chat",
            subtitle: "Available 24/7",
            onTap: () => _openLiveChat(),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          const SizedBox(height: 24),
          Text(
            "Common Issues",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildIssueTile(
            context,
            title: "Payment Issues",
            subtitle: "Problems with payments or transactions",
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildIssueTile(
            context,
            title: "Account Problems",
            subtitle: "Login, password, or account access",
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildIssueTile(
            context,
            title: "Order Issues",
            subtitle: "Questions about your orders",
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildIssueTile(
            context,
            title: "Technical Support",
            subtitle: "App bugs or technical difficulties",
            isDark: isDark,
            cardColor: cardColor!,
          ),
        ],
      ),
    );
  }

  Widget _buildContactOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
    required Color cardColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: ColorConstants().primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: ColorConstants().primaryColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right, color: isDark ? Colors.grey[400] : Colors.grey),
      ),
    );
  }

  Widget _buildIssueTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isDark,
    required Color cardColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right, color: isDark ? Colors.grey[400] : Colors.grey),
        onTap: () {},
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri emailUri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  void _openLiveChat() {}
}
