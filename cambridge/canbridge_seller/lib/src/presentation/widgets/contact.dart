import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:flutter/material.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';
import '../screens/chat/chat.dart';
import 'text_button.dart';

class ContactWidget extends StatelessWidget {
  const ContactWidget({super.key, required this.client, this.clientId});
  final Customer client;
  final int? clientId;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(constants.responsivePadding20),
      padding: EdgeInsets.all(constants.responsivePadding20),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ColorConstants().primaryColor)),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: const Size.fromRadius(20),
              child: client.profilePicture == null || client.profilePicture!.isEmpty
                  ? Image.network(
                      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(client.fullName ?? 'User')}&background=random&color=fff&size=100',
                      fit: BoxFit.cover,
                    )
                  : Image.network(client.profilePicture!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            flex: 1,
            child: Text(
              client.fullName!,
              style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: constants.responsiveFontSize16,
              ),
            ),
          ),
          const Spacer(),
          TextButtonWidget(
            buttonWidth: MediaQuery.of(context).size.width * 0.23,
            function: () {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    provider: client,
                    clientId: clientId ?? client.id,
                  ),
                ),
              );
            },
            text: 'Contact',
            fontSize: constants.responsiveFontSize14,
            padding: constants.responsivePadding10,
            hasShadow: false,
            isFilled: true,
            buttonColor: ColorConstants().primaryColor,
          ),
        ],
      ),
    );
  }
}
