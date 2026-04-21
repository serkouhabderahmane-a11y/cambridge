import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/shortbank.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_seller_clean/src/core/color_constants.dart';

class AddBankAccountInfoPage extends StatefulWidget {
  const AddBankAccountInfoPage({super.key});

  @override
  State<AddBankAccountInfoPage> createState() => _AddBankAccountInfoPageState();
}

class _AddBankAccountInfoPageState extends State<AddBankAccountInfoPage> {
  final _formKey = GlobalKey<FormState>();
  bool isFormValid = false;

  final TextEditingController _holderController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _swiftController = TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _confirmAccountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _holderController.addListener(_validateForm);
    _bankNameController.addListener(_validateForm);
    _swiftController.addListener(_validateForm);
    _accountNumberController.addListener(_validateForm);
    _confirmAccountController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      isFormValid = _holderController.text.isNotEmpty &&
          _bankNameController.text.isNotEmpty &&
          _swiftController.text.isNotEmpty &&
          _accountNumberController.text.isNotEmpty &&
          _confirmAccountController.text.isNotEmpty &&
          _accountNumberController.text == _confirmAccountController.text;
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
              "Add bank account info",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Account holder name
            _buildLabel("Account holder name"), const SizedBox(height: 16),
            _buildTextField(
              hint: "Account holder name",
              controller: _holderController,
            ),
            _buildDescription(
                "Please enter the full name of the account holder."),

            const SizedBox(height: 18),

            // Bank name
            _buildLabel("Bank name"), const SizedBox(height: 16),
            _buildTextField(
              hint: "Bank name",
              controller: _bankNameController,
            ),
            _buildDescription("Please enter the full name of your bank."),

            const SizedBox(height: 18),

            // SWIFT / BIC ID
            _buildLabel("SWIFT / BIC ID"), const SizedBox(height: 16),
            _buildTextField(
              hint: "SWIFT / BIC ID",
              controller: _swiftController,
            ),
            _buildDescription(
                "The SWIFT or BIC ID is typically 8 or 11 characters, and is located in your bank statement or account details."),

            const SizedBox(height: 18),

            // Account number
            _buildLabel("Account number"), const SizedBox(height: 16),
            _buildTextField(
              hint: "Account number",
              controller: _accountNumberController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            _buildTextField(
              hint: "Confirm account number",
              controller: _confirmAccountController,
              keyboardType: TextInputType.number,
            ),
            _buildDescription(
                "Enter the account number. This can usually be found within the account details."),

            const SizedBox(height: 24),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddInteracAccountInfoPage()),
                  );
                },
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
