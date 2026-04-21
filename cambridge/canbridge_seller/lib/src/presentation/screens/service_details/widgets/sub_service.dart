import 'package:canbridge_seller_clean/src/data/models/order_details.dart';

import '/src/presentation/widgets/icon_button.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_field.dart';
import 'edit_milestone.dart';

class SubServiceWidget extends StatefulWidget {
  SubServiceWidget({super.key, required this.subService});

  SubServices subService;

  @override
  State<SubServiceWidget> createState() => _SubServiceWidgetState();
}

class _SubServiceWidgetState extends State<SubServiceWidget> {
  bool showDetails = false;
  bool isPriceEdit = false;

  late TextEditingController priceController;

  @override
  void initState() {
    priceController = TextEditingController(text: widget.subService.price);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(
              top: constants.responsivePadding10,
              bottom: constants.responsivePadding10,
              left: constants.responsivePadding20,
              right: constants.responsivePadding20),
          decoration: BoxDecoration(
              color: ColorConstants().screenColor,
              boxShadow: [
                BoxShadow(
                    offset: const Offset(0, 0),
                    spreadRadius: 1,
                    blurRadius: 9,
                    color: ColorConstants().secondaryColor.withOpacity(0.25)),
              ],
              borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.subService.title!,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: constants.responsiveFontSize14),
                    ),
                    Text(
                      " \$ ${widget.subService.price}",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize14,
                        color: ColorConstants().secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              /*Padding(
                padding: EdgeInsets.only(
                    left: constants.responsivePadding20,
                    right: constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Price : ${widget.subService.price}",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: constants.responsiveFontSize13,
                            color: ColorConstants().secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  
                  ],
                ),
              ),*/
              if (isPriceEdit) const SizedBox(height: 10),
              if (isPriceEdit)
                TextFieldWidget(
                  hintText: "Set your price (CAD)",
                  controller: priceController,
                  isPassword: false,
                  validationFunction: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Price is required';
                    }
                    return null;
                  },
                  textInputType: TextInputType.number,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 1,
                  borderCircular: 10,
                  icon: Icon(
                    Icons.email_outlined,
                    color: ColorConstants().secondaryColor,
                  ),
                  showIcon: false,
                  isEnabled: isPriceEdit,
                  filledColor: ColorConstants().thirdColor,
                ),
              Container(
                padding: EdgeInsets.only(
                    left: constants.responsivePadding20,
                    right: constants.responsivePadding20),
                margin: const EdgeInsets.only(top: 5),
                child: Text(
                  widget.subService.description!,
                  style: TextStyle(
                      fontSize: constants.responsiveFontSize12,
                      fontWeight: FontWeight.w400,
                      color: ColorConstants().secondaryColor.withOpacity(0.6)),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: constants.responsivePadding20,
                    right: constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        if (showDetails == true) {
                          showDetails = false;
                        } else {
                          showDetails = true;
                        }
                        setState(() {});
                      },
                      child: Text(
                        "See Details",
                        style: TextStyle(
                          color: ColorConstants().primaryColor,
                          fontSize: constants.responsiveFontSize12,
                          decoration: TextDecoration.underline,
                          decorationColor: ColorConstants().primaryColor,
                        ),
                      ),
                    ),
                    GestureDetector(
                        onTap: () {
                          if (isPriceEdit) {
                            isPriceEdit = false;
                          } else {
                            isPriceEdit = true;
                          }
                          setState(() {});
                        },
                        child: Chip(
                          backgroundColor:
                              Colors.grey[200], // Light green background
                          avatar: Icon(
                            isPriceEdit
                                ? Icons.save
                                : Icons.edit, // Checkmark icon
                            color: ColorConstants()
                                .primaryColor, // Dark green for the icon
                          ),
                          label: Text(
                            isPriceEdit ? "save price" : "Edit Price",
                            style: TextStyle(
                              color: ColorConstants()
                                  .primaryColor, // Dark green text
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ))
                  ],
                ),
              ),
              if (!showDetails)
                const SizedBox(
                  height: 20,
                ),
              if (showDetails)
                for (int index = 0;
                    index < widget.subService.milestones!.length;
                    index++)
                  Padding(
                    padding: EdgeInsets.all(constants.responsivePadding20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.subService.milestones![index].title!,
                              style: TextStyle(
                                  color: ColorConstants().primaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: constants.responsiveFontSize14),
                            ),
                            InkWell(
                              onTap: () {
                                showDialog(
                                    context: navigatorKey.currentContext!,
                                    builder: (context) => Dialog(
                                          child: EditMilestoneDialog(
                                            title: widget.subService
                                                .milestones![index].title!,
                                            description: widget
                                                .subService
                                                .milestones![index]
                                                .description!,
                                          ),
                                        ));
                              },
                              child: Container(
                                padding: EdgeInsets.all(
                                    constants.responsivePadding5),
                                decoration: BoxDecoration(
                                    color: ColorConstants().primaryColor,
                                    borderRadius: BorderRadius.circular(5)),
                                child: Icon(
                                  Icons.edit_note,
                                  color: ColorConstants().screenColor,
                                ),
                              ),
                            )
                          ],
                        ),
                        Text(
                          "Completed Date: Dec15, 2024",
                          style: TextStyle(
                              color: ColorConstants().secondaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: constants.responsiveFontSize14),
                        ),
                        Text(
                          "Description",
                          style: TextStyle(
                            fontSize: constants.responsiveFontSize14,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                      ],
                    ),
                  ),
              if (showDetails) const SizedBox(height: 10),
              if (showDetails)
                Padding(
                  padding: EdgeInsets.only(
                      left: constants.responsivePadding20,
                      right: constants.responsivePadding20),
                  child: Text(
                    "Deadline",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize13,
                        color: ColorConstants().secondaryColor),
                  ),
                ),
              if (showDetails)
                Padding(
                  padding: EdgeInsets.only(
                      left: constants.responsivePadding20,
                      right: constants.responsivePadding20),
                  child: Text(
                    "Oct 12, 2024",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize13,
                        color: ColorConstants().fifthColor),
                  ),
                ),
              if (showDetails) const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
