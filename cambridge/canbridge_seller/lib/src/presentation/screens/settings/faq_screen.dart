import 'package:flutter/material.dart';
import '../../../core/color_constants.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const routeName = "/FAQ-Screen";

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
        title: Text("FAQ", style: TextStyle(color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.help_outline, color: ColorConstants().primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Find answers to commonly asked questions below.",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildFaqSection(
            title: "Getting Started",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            faqs: [
              _FaqItem(
                question: "How do I create an account?",
                answer: "Download the app and sign up using your email or phone number. Complete your profile verification to start accepting orders.",
              ),
              _FaqItem(
                question: "How do I verify my identity?",
                answer: "Go to Profile > Verification and upload the required documents (ID, business license, etc.). Verification typically takes 24-48 hours.",
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFaqSection(
            title: "Orders & Services",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            faqs: [
              _FaqItem(
                question: "How do I accept new orders?",
                answer: "Check your order dashboard for new requests. Review the details and accept or decline within the specified timeframe.",
              ),
              _FaqItem(
                question: "Can I cancel an order?",
                answer: "Yes, but only before starting the service. Contact the customer immediately and explain the situation. Frequent cancellations may affect your rating.",
              ),
              _FaqItem(
                question: "How do I deliver my service?",
                answer: "Once the service is complete, mark the order as delivered and upload any required proof or documentation.",
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFaqSection(
            title: "Payments",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            faqs: [
              _FaqItem(
                question: "When do I get paid?",
                answer: "Payments are processed within 3-5 business days after order completion and customer confirmation.",
              ),
              _FaqItem(
                question: "How do I withdraw funds?",
                answer: "Go to Payout in your settings and link your bank account or preferred payment method to withdraw available funds.",
              ),
              _FaqItem(
                question: "Why is my payment pending?",
                answer: "Payments may be held for verification or if there's a dispute. Contact support if it takes longer than 7 days.",
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFaqSection(
            title: "Account & Security",
            isDark: isDark,
            cardColor: cardColor!,
            textColor: textColor,
            faqs: [
              _FaqItem(
                question: "How do I change my password?",
                answer: "Go to Settings > Security > Change Password and follow the prompts to update your password.",
              ),
              _FaqItem(
                question: "How do I enable two-factor authentication?",
                answer: "Navigate to Settings > Security > Two-Factor Authentication and follow the setup instructions.",
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              "Still have questions? Contact Support",
              style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFaqSection({
    required String title,
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required List<_FaqItem> faqs,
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
        ...faqs.map((faq) => _FaqExpansionTile(faq: faq, isDark: isDark, cardColor: cardColor)),
      ],
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  _FaqItem({required this.question, required this.answer});
}

class _FaqExpansionTile extends StatelessWidget {
  final _FaqItem faq;
  final bool isDark;
  final Color cardColor;

  const _FaqExpansionTile({required this.faq, required this.isDark, required this.cardColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        iconColor: isDark ? Colors.grey[400] : Colors.grey,
        collapsedIconColor: isDark ? Colors.grey[400] : Colors.grey,
        title: Text(
          faq.question,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        children: [
          Text(
            faq.answer,
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
