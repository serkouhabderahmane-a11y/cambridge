import 'dart:developer';

import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_field.dart';

import '/main.dart';
import '/src/core/color_constants.dart';
import 'package:flutter/material.dart';

import '../../data/models/gig_category_model.dart';

class ServiceTypeDropdownWidget extends StatefulWidget {
  const ServiceTypeDropdownWidget({
    super.key,
    required this.controller,
    required this.builded,
    required this.chosencat,
    required this.isAirportSelectedFunction,
    required this.services,
  });

  final TextEditingController controller;
  final bool builded;
  final List<ServiceModelbeta> services;

  final Function(String, int) chosencat;
  final Function(bool) isAirportSelectedFunction;

  @override
  State<ServiceTypeDropdownWidget> createState() =>
      _ServiceTypeDropdownWidgetState();
}

class _ServiceTypeDropdownWidgetState extends State<ServiceTypeDropdownWidget> {
  GigCategoryModel? selectedServiceType;
  @override
  void initState() {
    super.initState();

    final controllerValue = widget.controller.text.trim();

    if (controllerValue.isNotEmpty && controllerValue != "0") {
      final match = constants.gigCategories
          .where((category) => category.name == controllerValue)
          .toList();

      selectedServiceType = match.isNotEmpty ? match.first : null;

      /*if (selectedServiceType != null) {
        _notifySelection();
      }*/
    }
  }

  void _notifySelection() {
    if (selectedServiceType != null) {
      if (!widget.builded) {
        widget.chosencat(selectedServiceType!.name, selectedServiceType!.id);
      }
      widget.isAirportSelectedFunction(
        selectedServiceType!.name == "Airport Pickup",
      );
    }
  }

  void _showServiceTypeBottomSheet(BuildContext context) {
    GigCategoryModel? tempSelected = selectedServiceType;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true, // Important for avoiding overlap
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(
            builder: (context, setStateBottomSheet) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Choose a service category",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 16),

                      // List of categories
                      ...constants.gigCategories.map((category) {
                        final isSelected = tempSelected?.id == category.id;

                        // check if category already exists in services
                        final alreadyExists = widget.services.any((s) =>
                            s.category?.id ==
                            category.id); // 👈 adjust depending on model

                        return GestureDetector(
                          onTap: alreadyExists
                              ? null // disable tap if already exists
                              : () {
                                  setStateBottomSheet(() {
                                    tempSelected = category;
                                  });
                                },
                          child: Opacity(
                            opacity: alreadyExists ? 0.4 : 1.0, // greyed out
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                  getDisplayName(category.name),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: alreadyExists
                                          ? Colors.grey
                                          : Colors.black,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!alreadyExists)
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? ColorConstants()
                                                .primaryColor
                                                .withOpacity(0.2)
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? ColorConstants().primaryColor
                                              : Colors.grey.shade400,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Icon(Icons.check,
                                              size: 16,
                                              color:
                                                  ColorConstants().primaryColor)
                                          : null,
                                    ),
                                  if (alreadyExists)
                                    const Icon(Icons.lock,
                                        size: 16, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),

                      const SizedBox(height: 20),

                      // Confirm button
                      TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width,
                        function: () {
                          setState(() {
                            selectedServiceType = tempSelected;
                            widget.controller.text =
                                selectedServiceType?.id.toString() ?? '';
                          });

                          if (selectedServiceType != null) {
                            widget.chosencat(selectedServiceType!.name,
                                selectedServiceType!.id);
                            widget.isAirportSelectedFunction(
                              selectedServiceType!.name == "Airport Pickup",
                            );
                          }
                          Navigator.pop(context);
                        },
                        text: 'Confirm',
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showServiceTypeBottomSheet(context),
      child: TextFieldLikeContainer(
        text: getDisplayName(selectedServiceType?.name),
        hintText: "Choose a service category",
        hasError: selectedServiceType == null,
        onTap: () => _showServiceTypeBottomSheet(context),
        assetImageSelected: getIconForService(selectedServiceType?.name ?? ""),
        borderCircular: 10,
        filledColor: ColorConstants().screenColor,
        textFieldWidth: MediaQuery.of(context).size.width,
      ),
    );
  }
}
