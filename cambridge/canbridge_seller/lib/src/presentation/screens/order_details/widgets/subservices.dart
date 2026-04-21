import 'dart:convert';

import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:video_player/video_player.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/order_details.dart';
import '../../../widgets/text_button.dart';
import '../../proof_for_milestone/proof_for_milestone.dart';

/*
class SubServicesWidget extends StatefulWidget {
  const SubServicesWidget(
      {super.key, required this.subServices, required this.orderId});
  final SubServices subServices;
  final String orderId;
  @override
  State<SubServicesWidget> createState() => _SubServicesWidgetState();
}

class _SubServicesWidgetState extends State<SubServicesWidget> {
  int activeStep = 1;

  @override
  Widget build(BuildContext context) {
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
          Text(
            "services",
            style: TextStyle(
                color: ColorConstants().primaryColor,
                fontSize: constants.responsiveFontSize18,
                fontWeight: FontWeight.w600),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 5),
            child: Row(
              children: [
                Text(
                  widget.subServices.title!,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16),
                ),
                const Spacer(),
                Text(
                  widget.subServices.status!,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16,
                      color: ColorConstants().fifthColor),
                ),
              ],
            ),
          ),
          EasyStepper(
            activeStep: activeStep,
            stepBorderRadius: 15,
            borderThickness: 2,
            stepRadius: 10,
            finishedStepBorderColor: ColorConstants().primaryColor,
            finishedStepTextColor: ColorConstants().primaryColor,
            finishedStepBackgroundColor: ColorConstants().primaryColor,
            activeStepIconColor: ColorConstants().primaryColor,
            showLoadingAnimation: false,
            showStepBorder: false,
            steps: [
              for (int index = 0;
                  index < widget.subServices.milestones!.length;
                  index++)
                EasyStep(
                  customStep:
                      widget.subServices.milestones![index].status != "pending"
                          ? Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: ColorConstants().primaryColor),
                                shape: BoxShape.circle,
                                color: ColorConstants().primaryColor,
                              ),
                              child: Icon(
                                Icons.check,
                                color: ColorConstants().screenColor,
                                size: 15,
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: ColorConstants().primaryColor),
                                  shape: BoxShape.circle,
                                  color: ColorConstants().screenColor),
                            ),
                  customTitle: Text(
                    widget.subServices.milestones![index].title!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ColorConstants().secondaryColor.withOpacity(0.3),
                        fontSize: constants.responsiveFontSize14),
                  ),
                ),
            ],
            onStepReached: (index) => setState(() => activeStep = index),
          ),
          Text(
            "Price : ${widget.subServices.price!}\$",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: constants.responsiveFontSize12),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5, top: 5),
            child: Text(
              widget.subServices.description!,
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.6)),
            ),
          ),
          Text(
            "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices.milestones![0].createdAt.toString()))}",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: 12),
          ),
          const SizedBox(
            height: 20,
          ),
          if (widget.subServices.pickupLatitude != null)
            Row(
              children: [
                Text(
                  "Pick up adress : ${widget.subServices.pickupAddress}",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16),
                ),
                Spacer(),
                Container(
                    width: 40.0, // Set the width of the square
                    height:
                        40.0, // Set the height of the square (equal to width)
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(12.0), // Rounded corners
                      border: Border.all(
                          color: ColorConstants().primaryColor,
                          width: 1.0), // Border styling
                    ),
                    child: IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => Dialog(
                              child: Container(
                                height: 400, // Adjust height
                                width: 300, // Adjust width
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white, // Dialog background color
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: FlutterMap(
                                          options: MapOptions(
                                              initialCenter: LatLng(
                                                widget.subServices
                                                        .pickupLatitude ??
                                                    0,
                                                widget.subServices
                                                        .pickupLongitude ??
                                                    0,
                                              ),
                                              minZoom: 10,
                                              initialZoom: 10),
                                          children: [
                                            TileLayer(
                                              urlTemplate:
                                                  'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                              subdomains: ['a', 'b', 'c'],
                                            ),
                                            MarkerLayer(
                                              markers: [
                                                Marker(
                                                  width: 80.0,
                                                  height: 80.0,
                                                  point: LatLng(
                                                    widget.subServices
                                                            .pickupLatitude ??
                                                        0,
                                                    widget.subServices
                                                            .pickupLongitude ??
                                                        0,
                                                  ),
                                                  child: Icon(
                                                    Icons.location_pin,
                                                    color: Colors.red,
                                                    size: 30,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context)
                                            .pop(); // Close the dialog
                                      },
                                      child: Text('Close'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        icon: Icon(Icons.location_pin,
                            color: ColorConstants().primaryColor)))
              ],
            ),
          if (widget.subServices.pickupLatitude != null)
            const SizedBox(
              height: 10,
            ),
          if (widget.subServices.dropoffLatitude != null)
            Row(
              children: [
                Text(
                  "Drop off adress : ${widget.subServices.pickupAddress}",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16),
                ),
                Spacer(),
                Container(
                    width: 40.0, // Set the width of the square
                    height:
                        40.0, // Set the height of the square (equal to width)
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(12.0), // Rounded corners
                      border: Border.all(
                          color: ColorConstants().primaryColor,
                          width: 1.0), // Border styling
                    ),
                    child: IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => Dialog(
                              child: Container(
                                height: 400, // Adjust height
                                width: 300, // Adjust width
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white, // Dialog background color
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: FlutterMap(
                                          options: MapOptions(
                                              initialCenter: LatLng(
                                                widget.subServices
                                                        .dropoffLatitude ??
                                                    0,
                                                widget.subServices
                                                        .dropoffLongitude ??
                                                    0,
                                              ),
                                              minZoom: 10,
                                              initialZoom: 10),
                                          children: [
                                            TileLayer(
                                              urlTemplate:
                                                  'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                              subdomains: ['a', 'b', 'c'],
                                            ),
                                            MarkerLayer(
                                              markers: [
                                                Marker(
                                                  width: 80.0,
                                                  height: 80.0,
                                                  point: LatLng(
                                                    widget.subServices
                                                            .dropoffLatitude ??
                                                        0,
                                                    widget.subServices
                                                            .dropoffLongitude ??
                                                        0,
                                                  ),
                                                  child: Icon(
                                                    Icons.location_pin,
                                                    color: Colors.red,
                                                    size: 30,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context)
                                            .pop(); // Close the dialog
                                      },
                                      child: Text('Close'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        icon: Icon(Icons.location_pin,
                            color: ColorConstants().primaryColor)))
              ],
            ),
          const SizedBox(
            height: 20,
          ),
          for (int i = 0; i < widget.subServices.milestones!.length; i++)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Milestone ${i + 1}",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16),
                ),
                Text(
                  "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices.milestones![i].createdAt.toString()))}",
                  style: TextStyle(
                      color: ColorConstants().secondaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize16),
                ),
                Row(
                  children: [
                    widget.subServices.milestones![i].status!.toLowerCase() !=
                            "pending"
                        ? Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ColorConstants().fifthColor),
                            child: Icon(
                              Icons.check,
                              color: ColorConstants().screenColor,
                              size: 15,
                            ),
                          )
                        : const SizedBox(),
                    const SizedBox(
                      width: 10,
                    ),
                    Text(
                      widget.subServices.milestones![i].status!,
                      style: TextStyle(
                          fontSize: constants.responsiveFontSize14,
                          fontWeight: FontWeight.w400),
                    )
                  ],
                ),
              ],
            ),
          //   const SizedBox(
          //     height: 20,
          //   ),
          //   Text(
          //     "Milestone 2",
          //     style: TextStyle(
          //         color: ColorConstants().primaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: constants.responsiveFontSize16),
          //   ),
          //   Text(
          //     "Completed Date: Dec15, 2024",
          //     style: TextStyle(
          //         color: ColorConstants().secondaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: constants.responsiveFontSize16),
          //   ),
          //   Text(
          //     "Encours",
          //     style: TextStyle(
          //         fontSize: constants.responsiveFontSize14,
          //         fontWeight: FontWeight.w400),
          //   ),
          const SizedBox(
            height: 20,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width * 0.3,
              function: () {
                navigatorKey.currentState?.push(
                  MaterialPageRoute(
                    builder: (context) => ProofForMilestoneScreen(
                      orderId: widget.orderId,
                      subServices: widget.subServices,
                    ),
                  ),
                );
              },
              text: 'View proof',
              fontSize: constants.responsiveFontSize14,
              padding: 10,
              hasShadow: false,
              isFilled: true,
              buttonColor: ColorConstants().secondaryColor,
            ),
          )
        ],
      ),
    );
  }
}
*/
class SubServiceOverview extends StatefulWidget {
  final List<SubServices> subServices;
  final String id;

  SubServiceOverview({required this.subServices, required this.id});

  @override
  _SubServiceOverviewState createState() => _SubServiceOverviewState();
}

class _SubServiceOverviewState extends State<SubServiceOverview> {
  int selectedIndex = 0; // Track the selected category index

  @override
  Widget build(BuildContext context) {
    // Filter sub-services into categories
    List<SubServices> inProgressServices = <SubServices>[];
    List<SubServices> notStartedServices = <SubServices>[];
    List<SubServices> finishedServices = <SubServices>[];

    for (var service in widget.subServices) {
      final milestoneStatuses =
          service.milestones?.map((milestone) => milestone.status).toList() ??
              [];

      if (milestoneStatuses.every((status) => status == 'completed')) {
        finishedServices.add(service);
      } else if (milestoneStatuses.every((status) => status != 'completed')) {
        notStartedServices.add(service);
      } else {
        inProgressServices.add(service);
      }
    }

    // Check if inProgressServices is empty, and switch to the second tab (Not Started)
    if (inProgressServices.isEmpty && selectedIndex == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          selectedIndex = 1; // Switch to "Not Started" tab
        });
      });
    }

    // Build the corresponding container based on the selected index
    Widget displayServices;
    if (selectedIndex == 0) {
      displayServices = buildSubServiceList(inProgressServices);
    } else if (selectedIndex == 1) {
      displayServices = buildSubServiceList(notStartedServices);
    } else {
      displayServices = buildSubServiceList(finishedServices);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: ColorConstants().primaryColor, // Border color
          width: 2.0, // Border width
        ),
        borderRadius:
            BorderRadius.circular(16.0), // Border radius for rounded corners
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Text(
              "Services Overview",
              style: TextStyle(
                color: ColorConstants().primaryColor,
                fontSize: constants.responsiveFontSize18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 10),
            _buildTabSelector(),
            SizedBox(height: 10),
            displayServices, // Display the services based on selected tab
          ],
        ),
      ),
    );
  }

  // Method to build the selector for changing between categories
  Widget _buildTabSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildTabButton('In Progress', 0),
        _buildTabButton('Not Started', 1),
        _buildTabButton('Finished', 2),
      ],
    );
  }

  // Method to build a button for each tab
  Widget _buildTabButton(String label, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex =
              index; // Change the selected index when a tab is clicked
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: selectedIndex == index
              ? ColorConstants().primaryColor
              : Colors.transparent, // Highlight selected tab
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: ColorConstants().primaryColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selectedIndex == index
                ? Colors.white
                : ColorConstants().primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Method to build the list of subservices for a given category
  Widget buildSubServiceList(List<SubServices> services) {
    if (services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline, // Error icon
              color: ColorConstants().primaryColor, // Icon color
              size: 48, // Icon size
            ),
            SizedBox(height: 8), // Space between icon and text
            Text(
              "No Milestones available.",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: services.map((service) {
        return SubServicesWidget(
          id: widget.id,
          f: (value) {
            if (value) {
              setState(() {
                // Add any logic for state change if needed
              });
            }
          },
          subServices: service,
        );
      }).toList(),
    );
  }
}

class SubServicesWidget extends StatefulWidget {
  const SubServicesWidget(
      {super.key,
      required this.subServices,
      required this.f,
      required this.id});
  final String id;
  final SubServices? subServices;
  final Function(bool) f;

  @override
  State<SubServicesWidget> createState() => _SubServicesWidgetState();
}

class _SubServicesWidgetState extends State<SubServicesWidget> {
  int activeStep = 1;
  bool _isExpanded = false;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(constants.responsivePadding20),
      margin: EdgeInsets.only(
        left: constants.responsivePadding20,
        right: constants.responsivePadding20,
        top: constants.responsivePadding10,
        bottom: constants.responsivePadding10,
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
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 5),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                  widget.f(_isExpanded);
                });
              },
              child: Row(
                children: [
                  Expanded(
                      child: Text(
                    widget.subServices!.title!,
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize16),
                  )),

                  Text(
                    "Milestone: ${getCompletedMilestones()}/${widget.subServices?.milestones?.length}",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize16,
                        color: ColorConstants().fifthColor),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  // Forward arrow icon
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.arrow_forward_ios,
                    color: ColorConstants().primaryColor,
                    size: 20,
                  ),
                ],
              ),
            )),
        if (_isExpanded) ...[
          SizedBox(
            height: 20,
          ),
          Text(
            "Descrition",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: 12),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5, top: 5),
            child: Text(
              widget.subServices!.description!,
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.6)),
            ),
          ),
          EasyStepper(
            activeStep: activeStep,
            stepBorderRadius: 15,
            borderThickness: 2,
            stepRadius: 10,
            finishedStepBorderColor: ColorConstants().primaryColor,
            finishedStepTextColor: ColorConstants().primaryColor,
            finishedStepBackgroundColor: ColorConstants().primaryColor,
            activeStepIconColor: ColorConstants().primaryColor,
            showLoadingAnimation: false,
            showStepBorder: false,
            steps: [
              for (int index = 0;
                  index < widget.subServices!.milestones!.length;
                  index++)
                EasyStep(
                  customStep:
                      widget.subServices!.milestones![index].status != "pending"
                          ? Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: ColorConstants().primaryColor),
                                shape: BoxShape.circle,
                                color: ColorConstants().primaryColor,
                              ),
                              child: Icon(
                                Icons.check,
                                color: ColorConstants().screenColor,
                                size: 15,
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: ColorConstants().primaryColor),
                                  shape: BoxShape.circle,
                                  color: ColorConstants().screenColor),
                            ),
                  customTitle: Text(
                    widget.subServices!.milestones![index].title!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ColorConstants().secondaryColor.withOpacity(0.3),
                        fontSize: constants.responsiveFontSize14),
                  ),
                ),
            ],
            onStepReached: (index) => setState(() => activeStep = index),
          ),

          /*
          Text(
            "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices!.milestones![0].createdAt.toString()))}",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: 12),
          ),*/
          const SizedBox(
            height: 20,
          ),
          for (int i = 0; i < widget.subServices!.milestones!.length; i++)
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              widget.subServices!.milestones![i].status!.toLowerCase() !=
                      "pending"
                  ? Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ColorConstants().fifthColor),
                      child: Icon(
                        Icons.check,
                        color: ColorConstants().screenColor,
                        size: 15,
                      ),
                    )
                  : const SizedBox(),
              SizedBox(
                width: 8,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Milestone $i",
                    style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize16),
                  ),
                  Text(
                    widget.subServices!.milestones![i].status!.toLowerCase() !=
                            "pending"
                        ? "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices!.milestones![i].createdAt.toString()))}"
                        : "in progress",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize14),
                  ),
                  /*  Row(
                    children: [
                      widget.subServices!.milestones![i].status!
                                  .toLowerCase() !=
                              "pending"
                          ? Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ColorConstants().fifthColor),
                              child: Icon(
                                Icons.check,
                                color: ColorConstants().screenColor,
                                size: 15,
                              ),
                            )
                          : const SizedBox(),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        widget.subServices!.milestones![i].status!,
                        style: TextStyle(
                          fontSize: constants.responsiveFontSize14,
                          fontWeight: FontWeight.w400,
                        ),
                      )
                    ],
                  ),*/
                  SizedBox(
                    height: 10,
                  )
                ],
              ),
            ]),
          //   const SizedBox(
          //     height: 20,
          //   ),
          //   Text(
          //     "Milestone 2",
          //     style: TextStyle(
          //         color: ColorConstants().primaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: constants.responsiveFontSize16),
          //   ),
          //   Text(
          //     "Completed Date: Dec15, 2024",
          //     style: TextStyle(
          //         color: ColorConstants().secondaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: constants.responsiveFontSize16),
          //   ),
          //   Text(
          //     "Encours",
          //     style: TextStyle(
          //         fontSize: constants.responsiveFontSize14,
          //         fontWeight: FontWeight.w400),
          //   ),
        ],
        const SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /*   Text(
              "Price : ${widget.subServices!.price!}\$",
              style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontWeight: FontWeight.w500,
                  fontSize: constants.responsiveFontSize16),
            ),*/
            Align(
              alignment: Alignment.centerRight,
              child: TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.3,
                function: () {
                  navigatorKey.currentState?.push(
                    MaterialPageRoute(
                      builder: (context) => ProofForMilestoneScreen(
                        orderId: widget.id,
                        subServices: widget.subServices!,
                      ),
                    ),
                  );
                },
                text: 'Update proof',
                fontSize: constants.responsiveFontSize14,
                padding: 10,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().secondaryColor,
              ),
            )
          ],
        ),
      ]),
    );
  }

  int getCompletedMilestones() {
    return widget.subServices?.milestones!
            .where((milestone) => milestone.proof != null)
            .length ??
        0;
  }
}
