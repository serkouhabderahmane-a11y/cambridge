import 'package:flutter/material.dart';
import 'package:canbridge_seller_clean/src/core/color_constants.dart';

class AddInteracAccountInfoPage extends StatefulWidget {
  const AddInteracAccountInfoPage({super.key});

  @override
  State<AddInteracAccountInfoPage> createState() =>
      _AddInteracAccountInfoPageState();
}

class _AddInteracAccountInfoPageState extends State<AddInteracAccountInfoPage> {
  final _formKey = GlobalKey<FormState>();
  bool isFormValid = false;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fullNameController.addListener(_validateForm);
    _emailController.addListener(_validateForm);
    _phoneController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      isFormValid = _fullNameController.text.isNotEmpty &&
          _emailController.text.isNotEmpty &&
          _phoneController.text.isNotEmpty;
    });
  }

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
          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            const Text(
              "Add Interac account info",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Full name
            _buildLabel("Full name"),
            const SizedBox(height: 16),
            _buildTextField(
              hint: "Full name",
              controller: _fullNameController,
            ),
            _buildDescription("Please enter your full name."),

            const SizedBox(height: 18),

            // Email
            _buildLabel("E-mail"),
            const SizedBox(height: 16),
            _buildTextField(
              hint: "E-mail",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            _buildDescription("Please provide your primary email address."),

            const SizedBox(height: 18),

            // Phone number
            _buildLabel("Phone number"),
            const SizedBox(height: 16),
            _buildTextField(
              hint: "Phone number",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            _buildDescription(
                "Please enter the phone number you use regularly."),

            const SizedBox(height: 24),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isFormValid ? () {} : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFormValid
                      ? ColorConstants().primaryColor
                      : Colors.grey.shade300,
                  foregroundColor:
                      isFormValid ? Colors.white : Colors.grey.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Continue",
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildDescription(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style:
            const TextStyle(fontSize: 13, color: Colors.black54, height: 1.3),
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: ColorConstants().primaryColor),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
