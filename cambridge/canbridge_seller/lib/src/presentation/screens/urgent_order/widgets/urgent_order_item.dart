import 'dart:async';
/*
import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/proof_for_milestone/widgets/proof.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/urgent_order/urgent_order.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/card.dart';
import '../../../widgets/text_button.dart';

class UrgentOrderItemWidget extends StatefulWidget {
  final OrderDetails order;
  const UrgentOrderItemWidget({super.key, required this.order});

  @override
  _UrgentOrderItemWidgetState createState() => _UrgentOrderItemWidgetState();
}

class _UrgentOrderItemWidgetState extends State<UrgentOrderItemWidget> {
  bool isAccepted = false;
  int remainingTime = 300; // 5 minutes countdown
  Timer? _timer;
  double distanceLeft = 5.0; // Example distance

  void startCountdown() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int sec = seconds % 60;
    return "$minutes:${sec.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 5, bottom: 5),
      child: CardWidget(
        child: Padding(
          padding: EdgeInsets.only(
              left: constants.responsivePadding20,
              right: constants.responsivePadding20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.order.title ?? "",
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                widget.order.customer.fullName ?? "",
                style: TextStyle(fontSize: constants.responsiveFontSize14),
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.monetization_on,
                    color: ColorConstants().fifthColor,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    widget.order.price.toString() ?? "",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize14,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.timer_rounded,
                    color: ColorConstants().fifthColor,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    widget.order.startDate.toString() ?? "",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize14,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on,
                    color: ColorConstants().fifthColor,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    "here it's used",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize14,
                    ),
                  ),
                ],
              ),
              if (isAccepted) ...[
                Divider(),
                Row(children: [
                  Icon(Icons.access_time, color: Colors.red),
                  SizedBox(width: 10),
                  Text("Temps restant: ${formatTime(remainingTime)}",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                ]),
                SizedBox(height: 5),
                Row(children: [
                  Icon(Icons.directions, color: Colors.blue),
                  SizedBox(width: 10),
                  Text(
                      "Distance restante: ${distanceLeft.toStringAsFixed(1)} km",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                ]),
                SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LocationPage(
                          paramLat: 40.7128,
                          paramLng: -74.0060,
                        ), // Example: New York
                      ),
                    );
                  },
                  icon: Icon(Icons.map),
                  label: Text("Voir la carte"),
                ),
              ] else ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButtonWidget(
                    buttonWidth: MediaQuery.of(context).size.width * 0.25,
                    function: () {
                      setState(() {
                        isAccepted = true;
                      });
                      startCountdown();
                    },
                    text: 'Accept',
                    fontSize: constants.responsiveFontSize14,
                    padding: constants.responsivePadding10,
                    hasShadow: false,
                    isFilled: false,
                    buttonColor: ColorConstants().primaryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
*/