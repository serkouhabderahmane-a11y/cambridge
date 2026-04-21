import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/data/repository_impl/api_repository_impl.dart';
import 'package:canbridge_seller_clean/src/domain/services_impl/order_services_impl.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/order_details.dart';
import '../../../../domain/services/order_servics.dart';
import '../../order_details/order_details.dart';
import '../../service_details/service_details.dart';
import '../../../../data/models/order_history_model.dart';

class OrderWidget extends StatefulWidget {
  OrderWidget({super.key, required this.status, required this.orderModel});

  String status;
  OrderModelbeta orderModel;

  @override
  State<OrderWidget> createState() => _OrderWidgetState();
}

class _OrderWidgetState extends State<OrderWidget> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () async {
          setState(() {
            isLoading = true;
          });
          OrderServices orderServices =
              OrderServicesImpl(apiRepository: ApiRepositoryImpl());
          OrdersDetails ordersDetails =
              await orderServices.getOrdersById(id: widget.orderModel.id!);
          setState(() {
            isLoading = false;
          });
          if (widget.status == "Negotiating") {
            navigatorKey.currentState?.pushNamed(
              ServiceDetailsScreen.routeName,
              arguments: RouteSettings(
                arguments: ordersDetails,
              ),
            );
          } else if (widget.status == "In-Progress") {
            navigatorKey.currentState?.pushNamed(
              OrdersDetailsScreen.routeName,
              arguments: RouteSettings(
                arguments: ordersDetails,
              ),
            );
          } else if (widget.status == "Completed") {
            /* navigatorKey.currentState?.pushNamed(
              OrdersDetailsScreen.routeName,
              arguments: RouteSettings(
                arguments: ordersDetails,
              ),
            );*/
          }
        },
        child: Container(
          padding: EdgeInsets.all(constants.responsivePadding20),
          margin: EdgeInsets.all(constants.responsivePadding10),
          decoration: BoxDecoration(
              color: ColorConstants().screenColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: widget.orderModel.isFromUrgent == true
                    ? Colors.orange
                    : widget.status == "In-Progress"
                        ? ColorConstants().primaryColor
                        : Colors.transparent,
                width: 2.0,
              ),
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
              // Profile Image and Name
              Row(
                children: [
                  ClipOval(
                    child: Image.network(
                      (widget.orderModel.customerProfilePicture?.isNotEmpty ?? false)
                          ? widget.orderModel.customerProfilePicture!
                          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(widget.orderModel.Client ?? 'User')}&background=random&color=fff&size=128',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.orderModel.Client ?? "",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorConstants().primaryColor,
                        ),
                      ),
                      SizedBox(height: 0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "Start: ${widget.orderModel.startDate.toString().substring(0, 10)}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (widget.orderModel.isUrgent == true || widget.orderModel.isFromUrgent == true)
                        Container(
                          margin: EdgeInsets.only(bottom: 4),
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.orderModel.isFromUrgent == true ? "Was Urgent" : "URGENT",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      RatingStars(
                        rating: 5,
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 15),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal, // Horizontal scrolling
                  child: Row(
                    children: widget.orderModel.subServices?.map((subService) {
                          IconData icon = Icons.star; // Default icon

                          if ((subService.category ?? "")
                                  .toLowerCase()
                                  .contains("airport") ??
                              false) {
                            icon = Icons.flight;
                          } else if ((subService.category ?? "")
                                  .toLowerCase()
                                  .contains("ride") ??
                              false) {
                            icon = Icons.directions_car;
                          }

                          return _buildContainer(getDisplayName(subService.title ?? "Service"),
                              "\$${subService.price ?? "0.00"}", icon, context);
                        }).toList() ??
                        [],
                  ),
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 10),
                  Text(
                    "${widget.orderModel.subServices?.length.toString() ?? "0"} services ",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants().secondaryColor,
                    ),
                  ),
                  Text(
                    " (${widget.orderModel.price ?? ""} \$)",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                  Spacer(),
                  InkWell(
                      onTap: () async {
                        setState(() {
                          isLoading = true;
                        });
                        OrderServices orderServices = OrderServicesImpl(
                            apiRepository: ApiRepositoryImpl());
                        OrdersDetails ordersDetails = await orderServices
                            .getOrdersById(id: widget.orderModel.id!);
                        setState(() {
                          isLoading = false;
                        });
                        if (widget.status == "Negotiating") {
                          navigatorKey.currentState?.pushNamed(
                            ServiceDetailsScreen.routeName,
                            arguments: RouteSettings(
                              arguments: ordersDetails,
                            ),
                          );
                        } else if (widget.status == "In-Progress") {
                          navigatorKey.currentState?.pushNamed(
                            OrdersDetailsScreen.routeName,
                            arguments: RouteSettings(
                              arguments: ordersDetails,
                            ),
                          );
                        } /*else if (widget.status == "Completed") {
                          navigatorKey.currentState?.pushNamed(
                            OrdersDetailsScreen.routeName,
                            arguments: RouteSettings(
                              arguments: ordersDetails,
                            ),
                          );
                        }*/
                      },
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 15, right: 15, top: 8, bottom: 8),
                        decoration: BoxDecoration(
                          color: widget.status == "In-Progress"
                              ? ColorConstants().primaryColor
                              : ColorConstants().primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "see details",
                          style: TextStyle(
                            color: ColorConstants().screenColor,
                            fontSize: constants.responsiveFontSize14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ))
                ],
              ),
            ],
          ),
        ));
  }

  Widget _buildContainer(
      String title, String price, IconData icon, BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // Get screen width
    double containerWidth = screenWidth * 0.6; // Set max width to 60% of screen

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.0),
      padding: EdgeInsets.only(
        left: 12.0,
        right: 12.0,
        top: 8.0,
        bottom: 8.0,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(20.0),
        color: Colors.white,
      ),
      width:
          containerWidth, // Width of each container (up to 60% of screen width)
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start, // Align items to the start
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Check Icon
          Icon(icon, color: ColorConstants().primaryColor, size: 24),
          SizedBox(width: 10), // Spacing between icon and text
          // Title
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              overflow:
                  TextOverflow.ellipsis, // Handle overflow if title is too long
            ),
          ),
          // Price in parentheses
          Text(
            "($price)",
            style: TextStyle(
              fontSize: 12,
              color: ColorConstants().primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
