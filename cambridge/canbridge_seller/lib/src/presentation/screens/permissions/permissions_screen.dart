import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../core/color_constants.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  static const routeName = "/Permissions-Screen";

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  bool _isLoading = true;
  bool _notificationsEnabled = false;
  bool _locationEnabled = false;
  bool _cameraEnabled = false;
  bool _storageEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? false;
      _locationEnabled = prefs.getBool('location_enabled') ?? false;
      _cameraEnabled = prefs.getBool('camera_enabled') ?? false;
      _storageEnabled = prefs.getBool('storage_enabled') ?? false;
      _isLoading = false;
    });
  }

  Future<void> _requestNotificationPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = settings.authorizationStatus == AuthorizationStatus.authorized;
    });
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
  }

  Future<void> _togglePermission(String permission, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      switch (permission) {
        case 'location':
          _locationEnabled = value;
          break;
        case 'camera':
          _cameraEnabled = value;
          break;
        case 'storage':
          _storageEnabled = value;
          break;
      }
    });
    await prefs.setBool('${permission}_enabled', value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Permissions", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                _buildPermissionTile(
                  icon: Icons.notifications_active,
                  title: "Notifications",
                  subtitle: "Receive order updates and messages",
                  value: _notificationsEnabled,
                  onTap: _requestNotificationPermission,
                  isPermissionRequest: true,
                ),
                const SizedBox(height: 12),
                _buildPermissionTile(
                  icon: Icons.location_on,
                  title: "Location",
                  subtitle: "Allow access to your location for accurate service",
                  value: _locationEnabled,
                  onChanged: (value) => _togglePermission('location', value),
                ),
                const SizedBox(height: 12),
                _buildPermissionTile(
                  icon: Icons.camera_alt,
                  title: "Camera",
                  subtitle: "Take photos for profile and documents",
                  value: _cameraEnabled,
                  onChanged: (value) => _togglePermission('camera', value),
                ),
                const SizedBox(height: 12),
                _buildPermissionTile(
                  icon: Icons.folder,
                  title: "Storage",
                  subtitle: "Access files for document uploads",
                  value: _storageEnabled,
                  onChanged: (value) => _togglePermission('storage', value),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ColorConstants().primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: ColorConstants().primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "You can change these permissions anytime from your device settings.",
                          style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPermissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    VoidCallback? onTap,
    ValueChanged<bool>? onChanged,
    bool isPermissionRequest = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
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
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: isPermissionRequest
            ? TextButton(
                onPressed: onTap,
                child: Text(
                  value ? "Enabled" : "Enable",
                  style: TextStyle(
                    color: value ? Colors.green : ColorConstants().primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: ColorConstants().primaryColor.withValues(alpha: 0.5),
                thumbColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return ColorConstants().primaryColor;
                  }
                  return Colors.grey;
                }),
              ),
      ),
    );
  }
}
