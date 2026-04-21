import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? urgentOnTap;
  final int? urgentCount;
  final VoidCallback? logoOnTap;
  final VoidCallback? supportOnTap;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.urgentOnTap,
    this.urgentCount,
    this.logoOnTap,
    this.supportOnTap,
  }) : super(key: key);

  Future<void> _makeSupportCall() async {
    final Uri phoneUri = Uri.parse('tel:+639983225273');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo - Clickable
          GestureDetector(
            onTap: logoOnTap ?? () => Navigator.pushNamed(context, '/home'),
            child: SizedBox(
              height: 30,
              child: Image.asset("assets/images/logo.png"),
            ),
          ),

          // Title
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF1B2E59),
              fontWeight: FontWeight.w500,
            ),
          ),

          // Icons
          Row(
            children: [
              if (urgentOnTap != null)
                InkWell(
                  onTap: urgentOnTap,
                  child: Stack(
                    children: [
                      Image.asset(
                        "assets/images/Vector (6).png",
                        width: 25,
                      ),
                      if (urgentCount != null && urgentCount! > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              urgentCount.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: () {},
                  child: Image.asset(
                    "assets/images/Vector (6).png",
                    width: 25,
                  ),
                ),
              const SizedBox(width: 10),
              // Support Call Icon (replacing notification)
              InkWell(
                onTap: supportOnTap ?? _makeSupportCall,
                child: Icon(
                  Icons.phone_in_talk,
                  color: Color(0xFF1B2E59),
                  size: 25,
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: Colors.grey[300],
          height: 1,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}
