import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

/// =======================
/// CHAT CONTACT MODEL
/// =======================
class ChatContact {
  final int chatId;
  final String customerName;
  final String customerid;
  final String customerProfileImage;
  final String providerName;
  final String providerProfileImage;
  final String message;
  final String time;
  final bool isRead;
  final int senderId;
  final int receiverId;
  final String conversationStatus;

  ChatContact({
    required this.chatId,
    required this.customerName,
    required this.customerid,
    required this.customerProfileImage,
    required this.providerName,
    required this.providerProfileImage,
    required this.message,
    required this.time,
    required this.isRead,
    required this.senderId,
    required this.receiverId,
    required this.conversationStatus,
  });

  /// ✅ SAFE factory for NEW API structure
  factory ChatContact.fromJson(
    Map<String, dynamic> json,
    int providerId, // 👈 logged-in provider id
  ) {
    final List messages = json['messages'] ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;

    final sender = lastMessage?['sender'];
    final receiver = lastMessage?['receiver'];

    final int senderId =
        sender != null ? int.tryParse(sender['id'].toString()) ?? 0 : 0;

    final int receiverId =
        receiver != null ? int.tryParse(receiver['id'].toString()) ?? 0 : 0;

    /// ✅ UNREAD LOGIC
    /// unread ONLY if:
    /// - last message sent by customer
    /// - is_read == 0
    final bool isRead =
        lastMessage?['is_read'] == 1 || senderId == providerId;

    return ChatContact(
      chatId: json['id'] ?? 0,
      customerid: json['customer']['id'].toString(),
      customerName: json['customer']['full_name'] ?? '',
      customerProfileImage: json['customer']['profile_picture'] ?? '',
      providerName: json['provider']['full_name'] ?? '',
      providerProfileImage: json['provider']['profile_picture'] ?? '',
      message: lastMessage?['content'] ?? '',
      time: lastMessage?['created_at'] ?? '',
      isRead: isRead,
      senderId: senderId,
      receiverId: receiverId,
      conversationStatus:
          senderId == providerId ? 'Provider Sent' : 'Customer Sent',
    );
  }
}

/// =======================
/// CHAT CONTACT WIDGET
/// =======================
class ChatContactWidget extends StatelessWidget {
  final ChatContact contact;

  const ChatContactWidget({
    super.key,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// Avatar
        ClipOval(
          child: SizedBox.fromSize(
            size: const Size.fromRadius(30),
            child: contact.customerProfileImage.isNotEmpty
                ? Image.network(
                    contact.customerProfileImage,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    'https://ui-avatars.com/api/?name=${Uri.encodeComponent(contact.customerName.isEmpty ? 'User' : contact.customerName)}&background=random&color=fff&size=128',
                    fit: BoxFit.cover,
                  ),
          ),
        ),

        const SizedBox(width: 12),

        /// Name + Message
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contact.customerName,
                style: TextStyle(
                  fontWeight:
                      contact.isRead ? FontWeight.w600 : FontWeight.w800,
                  fontSize: constants.responsiveFontSize17,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                contact.message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight:
                      contact.isRead ? FontWeight.w400 : FontWeight.w700,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants()
                      .secondaryColor
                      .withOpacity(contact.isRead ? 0.5 : 1),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        /// Time + Unread indicator
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              contact.time,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: constants.responsiveFontSize12,
                color:
                    ColorConstants().secondaryColor.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 6),

            /// 🔴 VISUAL UNREAD INDICATOR
            if (!contact.isRead)
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              )
            else
              Icon(
                Icons.check,
                size: 16,
                color: ColorConstants().primaryColor,
              ),
          ],
        ),
      ],
    );
  }
}
