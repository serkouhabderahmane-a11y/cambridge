import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';

class ArrivalDetailsWidget extends StatelessWidget {
  final String dateTime;
  final String airportName;
  final String destination;

  const ArrivalDetailsWidget({
    super.key,
    required this.dateTime,
    required this.airportName,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontWeight: FontWeight.bold);
    var valueStyle = TextStyle(
      fontSize: 15,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date & Time of Arrival
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(dateTime, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Airport of Arrival (Updated to match the first widget structure)
        Row(
          children: [
            Icon(Icons.location_on,
                size: 18, color: ColorConstants().primaryColor),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Airport of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(airportName, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // City of Destination (Updated to match the first widget structure)
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('City of destination', style: labelStyle),
                const SizedBox(height: 4),
                Text(destination, style: valueStyle),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class AddOnsConfirmationWidget extends StatelessWidget {
  final String addOns;
  final VoidCallback onViewMore;
  final VoidCallback onConfirm;

  const AddOnsConfirmationWidget({
    super.key,
    required this.addOns,
    required this.onViewMore,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add-ons label with icon
          const Row(
            children: [
              /*Icon(Icons.add, color: Colors.grey),
              SizedBox(width: 6),*/
              Text(
                'Add-ons',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Add-ons content
          Text(addOns),

          const SizedBox(height: 16),

          // View More + Confirm in a row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onViewMore,
                child: Text(
                  'View more',
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.check_circle_outline, size: 20),
                label: const Text('Confirm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants().primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          SizedBox(
            height: 30,
            child: Image.asset("assets/images/logo.png"),
          ),

          // Title
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFF1B2E59), // or use your ColorConstants
              fontWeight: FontWeight.w500,
            ),
          ),

          // Icons
          Row(
            children: [
              InkWell(
                onTap: () {},
                child: Image.asset(
                  "assets/images/Vector (6).png",
                  width: 25,
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {},
                child: Image.asset(
                  "assets/images/Vector (7).png",
                  width: 25,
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
