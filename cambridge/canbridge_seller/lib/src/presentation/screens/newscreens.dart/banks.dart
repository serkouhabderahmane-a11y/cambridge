import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/addbank.dart';
import 'package:flutter/material.dart';

class AddPayoutMethodPage extends StatefulWidget {
  const AddPayoutMethodPage({super.key});

  @override
  State<AddPayoutMethodPage> createState() => _AddPayoutMethodPageState();
}

class _AddPayoutMethodPageState extends State<AddPayoutMethodPage> {
  String selectedMethod = "Interac";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Add a payout method",
          style: TextStyle(
              fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.black),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Let’s add a payout method",
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "To start, let us know where you’d like us to send your money.",
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),
              ],
            ),
          ),
          SizedBox(height: 32),

          // Question
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "How would you like to get paid ?",
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),

          // Interac option
          _buildOption(
            icon: Image.asset(
              "assets/images/image 31.png",
              height: 22,
            ),
            title: "Interac",
            subtitle1: "1 business day",
            subtitle2: "Interac fees may apply",
            value: "Interac",
          ),
          Divider(color: Colors.grey.shade300, height: 1),

          // Bank account option
          _buildOption(
            icon: const Icon(Icons.account_balance,
                size: 24, color: Colors.black87),
            title: "Bank account",
            subtitle1: "3–5 business days",
            subtitle2: "No fees",
            value: "Bank",
          ),

          const Spacer(),

          // Continue button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddBankAccountInfoPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants().primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text(
                  "Continue",
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required Widget icon,
    required String title,
    required String subtitle1,
    required String subtitle2,
    required String value,
  }) {
    final isSelected = selectedMethod == value;
    return InkWell(
      onTap: () => setState(() => selectedMethod = value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "• $subtitle1",
                    style:
                        const TextStyle(fontSize: 13.8, color: Colors.black87),
                  ),
                  Text(
                    "• $subtitle2",
                    style:
                        const TextStyle(fontSize: 13.8, color: Colors.black87),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected
                  ? ColorConstants().primaryColor
                  : Colors.grey.shade400,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
