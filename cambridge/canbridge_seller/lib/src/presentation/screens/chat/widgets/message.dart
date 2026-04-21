import 'package:flutter/material.dart';
import 'package:canbridge_seller_clean/src/presentation/services/optimized_chat_service.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
class MessageWidget extends StatelessWidget {
  final String message;
  final bool condition; // true if mine
  final String client;
  final String seller;
  final bool showAvatar;
  final bool isRead;
  final String clientName;
  final String sellerName;
  final MessageStatus messageStatus;

  const MessageWidget({
    super.key,
    required this.message,
    required this.condition,
    required this.client,
    required this.seller,
    required this.showAvatar,
    required this.isRead,
    this.clientName = '',
    this.sellerName = '',
    this.messageStatus = MessageStatus.delivered,
  });

  String _getAvatarUrl(bool isMine) {
    final url = isMine ? seller : client;
    if (url.isNotEmpty) return url;
    final name = isMine ? sellerName : clientName;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name.isEmpty ? 'User' : name)}&background=random&color=fff&size=64';
  }

  @override
  Widget build(BuildContext context) {
    final avatarWidget = ClipOval(
      child: SizedBox.fromSize(
        size: const Size.fromRadius(15),
        child: Image.network(
          _getAvatarUrl(condition),
          fit: BoxFit.cover,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (condition) const Spacer(),

          if (!condition)
            showAvatar ? avatarWidget : const SizedBox(width: 30),
          if (!condition) const SizedBox(width: 10),

          Column(
            crossAxisAlignment:
                condition ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: condition
                      ? ColorConstants().primaryColor
                      : ColorConstants().secondaryColor.withOpacity(0.05),
                ),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.55,
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: condition
                        ? ColorConstants().screenColor
                        : ColorConstants().secondaryColor,
                  ),
                ),
              ),

              /// Status indicator for my messages
              if (condition)
                Padding(
                  padding: const EdgeInsets.only(top: 3, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (messageStatus == MessageStatus.sending)
                        SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(
                            strokeWidth: 1,
                            color: Colors.grey.withOpacity(0.8),
                          ),
                        )
                      else if (messageStatus == MessageStatus.failed)
                        Icon(
                          Icons.error_outline,
                          size: 12,
                          color: Colors.red.withOpacity(0.8),
                        )
                      else
                        Text(
                          isRead ? "Read" : "Sent",
                          style: TextStyle(
                            fontSize: 10,
                            color: isRead 
                                ? Colors.green 
                                : Colors.grey.withOpacity(0.8),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),

          if (condition) const SizedBox(width: 10),
          if (condition)
            showAvatar ? avatarWidget : const SizedBox(width: 30),
        ],
      ),
    );
  }
}
