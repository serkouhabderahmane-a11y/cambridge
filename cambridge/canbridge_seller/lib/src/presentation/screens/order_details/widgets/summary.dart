import 'package:canbridge_seller_clean/src/data/models/milestone_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/confirm_order.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/order_details/widgets/contract_document.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/urgent_order/urgent_order.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/card.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/heading.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/order_details.dart';

class SummaryWidget extends StatelessWidget {
//   final List<Milestones> mileStones = [];
  const SummaryWidget({super.key, required this.ordersDetails});
  final OrdersDetails? ordersDetails;
  @override
  Widget build(BuildContext context) {
//     getAllMileStone();
//     print(mileStones.length);
    return Container(
      padding: EdgeInsets.all(constants.responsivePadding20),
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20,
          top: constants.responsivePadding10,
          bottom: constants.responsivePadding10),
      decoration: BoxDecoration(
          color: ColorConstants().screenColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 0),
                blurRadius: 9,
                spreadRadius: 1,
                color: ColorConstants().secondaryColor.withOpacity(0.25))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Service overview",
                style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontSize: constants.responsiveFontSize18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "C\$ ${ordersDetails?.totalPrice ?? ""}", // You can replace this with the dynamic pricing value
                style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontSize: constants.responsiveFontSize18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(bottom: constants.responsivePadding20),
            child: Text(
              ordersDetails?.description ?? "",
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.6)),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(
              children: [
                // Add a progress bar here instead of the previous icon and text
                const SizedBox(width: 10),
                // Progress Bar
                Container(
                  width: MediaQuery.of(context).size.width *
                      0.2, // Set a fixed width for the progress bar
                  child: LinearProgressIndicator(
                    value: calculateMilestonesCompletionPercentage() /
                        100, // Ensure percentage is between 0 and 1
                    backgroundColor: Colors
                        .grey[300], // Background color of the progress bar
                    valueColor: AlwaysStoppedAnimation<Color>(
                        ColorConstants().primaryColor), // Progress color
                    minHeight: 8, // Height of the progress bar
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  "${calculateMilestonesCompletionPercentage().toStringAsFixed(0)} % COMPLETED",
                  style: TextStyle(
                      color: ColorConstants().secondaryColor,
                      fontWeight: FontWeight.w400,
                      fontSize: constants.responsiveFontSize12),
                ),
              ],
            ),
            Spacer(),
            TextButtonWidget(
              buttonWidth: 100,
              function: () {
                showModalBottomSheet(
                  context: context,
                  builder: (BuildContext context) {
                    return Padding(
                        padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom),
                        child: SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(),
                            child: NewCardWidget(
                              ordersDetails: ordersDetails!,
                              title: "Terms and conditions ",
                              description:
                                  (ordersDetails?.termsAndConditions ?? [])
                                      .map(
                                        (term) => term.description,
                                      )
                                      .join('\n\n'),
                            ),
                          ),
                        ));
                  },
                  isScrollControlled: true,
                );
              },
              text: 'See terms',
              fontSize: constants.responsiveFontSize14,
              padding: constants.responsivePadding5,
              hasShadow: false,
              isFilled: true,
              buttonColor: ColorConstants().primaryColor,
            )
          ]),
        ],
      ),
    );
  }

  double calculateMilestonesCompletionPercentage() {
    int totalMilestones = 0;
    int completedMilestones = 0;

    print("Starting milestone completion calculation.");

    for (SubServices subService in ordersDetails?.subServices ?? []) {
      for (Milestones milestone in subService.milestones ?? []) {
        totalMilestones++;

        // Check if the milestone is completed (assuming there's a field like 'status')
        if (milestone.status != 'pending') {
          completedMilestones++;
        }
      }
    }

    // Calculate the percentage if there are milestones
    if (totalMilestones > 0) {
      double percentage = (completedMilestones / totalMilestones) * 100;
      return percentage; // Return the percentage with two decimal places
    } else {
      return 0; // No milestones to track
    }
  }
//   void getAllMileStone() {
//     for (var e in ordersDetails!.subServices!) {
//       for (var ml in e.milestones!) {
//         mileStones.add(ml);
//       }
//     }
//   }
}

class NewCardWidget extends StatelessWidget {
  NewCardWidget(
      {super.key,
      required this.title,
      required this.description,
      required this.ordersDetails});
  OrdersDetails ordersDetails;
  String title;
  String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      /* margin: EdgeInsets.only(
        left: constants.responsivePadding20,
        right: constants.responsivePadding20,
        top: constants.responsivePadding10,
        bottom: constants.responsivePadding10,
      ),
      padding: EdgeInsets.all(
        constants.responsivePadding20,
      ),
      decoration: BoxDecoration(
        color: ColorConstants().screenColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 0),
            blurRadius: 9,
            spreadRadius: 1,
            color: ColorConstants().secondaryColor.withOpacity(0.25),
          )
        ],
      ),*/
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ContractDocumentWidget(
            title: "See Conditions",
            buttonText: "View Condition",
            onPressedFunction: () {},
            isCalender: true,
            proof: ordersDetails.proof,
            termsAndConditions: ordersDetails.termsAndConditions!,
          ),
          /*  HeadingWidget(
            title: title,
            color: ColorConstants().primaryColor,
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            description,
            style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontWeight: FontWeight.w400,
              fontSize: constants.responsiveFontSize14,
            ),
          )*/
        ],
      ),
    );
  }
}

class NewMissionWidget extends StatelessWidget {
  final OrdersDetails order; // Declare the 'order' field

  // Constructor for initializing the widget with 'order' parameter
  const NewMissionWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.6), // Darker shadow color with increased opacity
            blurRadius:
                12.0, // Larger blur for a softer, more spread-out shadow
            spreadRadius: 8, // Extra spread for a bigger shadow effect
            offset:
                Offset(6, 10), // Adjusted position for a more prominent shadow
          ),
        ],

        /* border: Border(
          top: BorderSide(
            color: ColorConstants().primaryColor,
            width: 2.0,
          ),
        ),*/
      ),
      child: Stack(
        children: [
          // Charging background
          Positioned.fill(
            child: AnimatedChargingBackground(),
          ),
          Container(
            padding: EdgeInsets.all(constants.responsivePadding20),
            child: Row(
              children: [
                // First Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MovingArrow(),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: constants.responsivePadding5,
                        ),
                        child: Text(
                          "Description for Milestone 1 for Sub-Service 1",
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: constants.responsiveFontSize12,
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Should started at",
                      style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize12,
                      ),
                    ),
                    Text(
                      "Dec 15, 2024",
                      style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize12,
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width * 0.3,
                        function: () {},
                        text: 'Mark as done',
                        fontSize: constants.responsiveFontSize14,
                        padding: 10,
                        margin: false,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().secondaryColor,
                      ),
                    )
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Milestones? getNextMilestone(OrdersDetails order) {
    List<Milestones> upcomingMilestones = [];

    for (SubServices subService in order.subServices ?? []) {
      for (Milestones milestone in subService.milestones ?? []) {
        if (milestone.status == 'pending') {
          upcomingMilestones.add(milestone);
        }
      }
    }

    if (upcomingMilestones.isNotEmpty) {
      return upcomingMilestones.first;
    } else {
      return null;
    }
  }
}

class MovingArrow extends StatefulWidget {
  @override
  _MovingArrowState createState() => _MovingArrowState();
}

class _MovingArrowState extends State<MovingArrow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
            offset: Offset(_animation.value, 0),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_forward,
                  size: 25,
                  weight: 50,
                  color: ColorConstants().primaryColor.withOpacity(0.7),
                ),
                SizedBox(width: 8),
                Text(
                  "Next mission",
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: constants.responsiveFontSize18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ));
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class AnimatedChargingBackground extends StatefulWidget {
  @override
  _AnimatedChargingBackgroundState createState() =>
      _AnimatedChargingBackgroundState();
}

class _AnimatedChargingBackgroundState extends State<AnimatedChargingBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              colors: [
                ColorConstants().screenColor.withOpacity(0.1),
                ColorConstants().screenColor.withOpacity(0.1),
                ColorConstants().screenColor.withOpacity(0.1),
              ],
              stops: [
                _controller.value - 0.3,
                _controller.value,
                _controller.value + 0.3,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              tileMode: TileMode.mirror,
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: Container(color: ColorConstants().screenColor),
        );
      },
    );
  }
}
