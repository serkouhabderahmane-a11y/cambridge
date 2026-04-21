import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/color_constants.dart';

class LetsConnectScreen extends StatelessWidget {
  const LetsConnectScreen({super.key});

  static const routeName = "/Lets-Connect-Screen";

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
        title: Text("Let's Connect", style: TextStyle(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.handshake_outlined,
                  size: 48,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  "Stay Connected",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Follow us on social media to get updates, news, and connect with our community.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Social Media",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildSocialTile(
            context,
            icon: Icons.facebook,
            color: const Color(0xFF1877F2),
            title: "Facebook",
            subtitle: "Follow our official page",
            onTap: () => _openUrl('https://facebook.com/canbridge'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildSocialTile(
            context,
            icon: Icons.alternate_email,
            color: const Color(0xFF1DA1F2),
            title: "Twitter",
            subtitle: "Get instant updates",
            onTap: () => _openUrl('https://twitter.com/canbridge'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildSocialTile(
            context,
            icon: Icons.camera_alt_outlined,
            color: const Color(0xFFE4405F),
            title: "Instagram",
            subtitle: "See our latest posts",
            onTap: () => _openUrl('https://instagram.com/canbridge'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildSocialTile(
            context,
            icon: Icons.business_outlined,
            color: const Color(0xFF0A66C2),
            title: "LinkedIn",
            subtitle: "Connect professionally",
            onTap: () => _openUrl('https://linkedin.com/company/canbridge'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildSocialTile(
            context,
            icon: Icons.play_circle_outline,
            color: const Color(0xFFFF0000),
            title: "YouTube",
            subtitle: "Watch tutorials and demos",
            onTap: () => _openUrl('https://youtube.com/@canbridge'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          const SizedBox(height: 24),
          Text(
            "Community",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildCommunityTile(
            context,
            icon: Icons.forum_outlined,
            title: "Community Forum",
            subtitle: "Join discussions with other sellers",
            onTap: () => _openUrl('https://community.canbridge.com'),
            isDark: isDark,
            cardColor: cardColor!,
          ),
          _buildCommunityTile(
            context,
            icon: Icons.groups_outlined,
            title: "Seller Community",
            subtitle: "Connect with fellow service providers",
            onTap: () {},
            isDark: isDark,
            cardColor: cardColor!,
          ),
          const SizedBox(height: 24),
          Text(
            "Newsletter",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.newspaper, color: ColorConstants().primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Subscribe to our Newsletter",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "Get the latest updates, tips, and news delivered to your inbox.",
                  style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: "Enter your email",
                          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey),
                          filled: true,
                          fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Subscribed successfully!")),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstants().primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      child: const Text("Subscribe"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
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
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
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
        trailing: Icon(Icons.open_in_new, size: 18, color: isDark ? Colors.grey[400] : Colors.grey),
      ),
    );
  }

  Widget _buildCommunityTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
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
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: ColorConstants().primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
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

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
