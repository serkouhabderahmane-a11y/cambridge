import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class TextFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  String hintText;
  bool isPassword;
  String? Function(String?) validationFunction;
  bool isEnabled;
  TextInputType textInputType;
  double textFieldWidth;
  Function(String?) onValueChange;
  int maxLines;
  Icon icon;
  double borderCircular;
  bool showIcon;
  Color filledColor;
  FocusNode? node;
  TextFieldWidget(
      {super.key,
      required this.controller,
      required this.hintText,
      required this.isPassword,
      required this.validationFunction,
      required this.textInputType,
      required this.textFieldWidth,
      required this.onValueChange,
      required this.maxLines,
      required this.icon,
      required this.borderCircular,
      required this.showIcon,
      required this.isEnabled,
      required this.filledColor,
      this.node});

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  bool viewPassword = false;

  @override
  void initState() {
    super.initState();
    viewPassword = !widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.textFieldWidth,
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      child: Column(
        children: [
          TextFormField(
            focusNode: widget.node,
            controller: widget.controller,
            textInputAction: TextInputAction.next,
            keyboardType: widget.textInputType,
            obscureText: !viewPassword,
            onChanged: widget.onValueChange,
            maxLines: viewPassword ? widget.maxLines : 1,
            enabled: widget.isEnabled,
            style: TextStyle(
                color: Colors.black,
                fontSize: constants.responsiveFontSize16,
                fontWeight: FontWeight.w400),
            decoration: InputDecoration(
                fillColor: widget.filledColor,
                filled: true,
                prefixIcon: widget.showIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                              viewPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: ColorConstants().primaryColor,
                            ),
                            onPressed: () {
                              if (viewPassword == true) {
                                viewPassword = false;
                              } else {
                                viewPassword = true;
                              }
                              setState(() {});
                            },
                          )
                        : widget.icon
                    : null,
                isDense: true,
                contentPadding: EdgeInsets.all(20),
                hintText: widget.hintText,
                hintStyle: TextStyle(
                    color: ColorConstants().Greytext,
                    fontSize: constants.responsiveFontSize16,
                    fontWeight: FontWeight.w400),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                disabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5,
                      color: !widget.isEnabled
                          ? ColorConstants().borderColor
                          : Colors.black12),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.50, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                )),
            validator: widget.validationFunction,
          ),
        ],
      ),
    );
  }
}

class TextFieldWidgetcreation extends StatefulWidget {
  final TextEditingController controller;

  String hintText;
  bool isPassword;
  String? Function(String?) validationFunction;
  bool isEnabled;
  TextInputType textInputType;
  double textFieldWidth;
  Function(String?) onValueChange;
  int maxLines;
  Icon icon;
  double borderCircular;
  bool showIcon;
  Color filledColor;
  FocusNode? node;
  TextFieldWidgetcreation(
      {super.key,
      required this.controller,
      required this.hintText,
      required this.isPassword,
      required this.validationFunction,
      required this.textInputType,
      required this.textFieldWidth,
      required this.onValueChange,
      required this.maxLines,
      required this.icon,
      required this.borderCircular,
      required this.showIcon,
      required this.isEnabled,
      required this.filledColor,
      this.node});

  @override
  State<TextFieldWidgetcreation> createState() =>
      _TextFieldWidgetcreationState();
}

class _TextFieldWidgetcreationState extends State<TextFieldWidgetcreation> {
  bool viewPassword = false;

  @override
  void initState() {
    super.initState();
    viewPassword = !widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.textFieldWidth,
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      child: Column(
        children: [
          TextFormField(
            focusNode: widget.node,
            controller: widget.controller,
            textInputAction: TextInputAction.next,
            keyboardType: widget.textInputType,
            obscureText: !viewPassword,
            onChanged: widget.onValueChange,
            maxLines: viewPassword ? widget.maxLines : 1,
            enabled: widget.isEnabled,
            style: TextStyle(
                color: Colors.black,
                fontSize: constants.responsiveFontSize16,
                fontWeight: FontWeight.w400),
            decoration: InputDecoration(
                fillColor: widget.filledColor,
                filled: true,
                prefixIcon: widget.showIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                              viewPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: ColorConstants().primaryColor,
                            ),
                            onPressed: () {
                              if (viewPassword == true) {
                                viewPassword = false;
                              } else {
                                viewPassword = true;
                              }
                              setState(() {});
                            },
                          )
                        : widget.icon
                    : null,
                isDense: true,
                contentPadding: EdgeInsets.all(constants.responsivePadding20),
                hintText: widget.hintText,
                hintStyle: TextStyle(
                    color: ColorConstants().Greytext,
                    fontSize: constants.responsiveFontSize16,
                    fontWeight: FontWeight.w400),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                disabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5,
                      color: !widget.isEnabled
                          ? ColorConstants().borderColor
                          : Colors.black12),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.50, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                )),
            validator: widget.validationFunction,
          ),
        ],
      ),
    );
  }
}

class PhoneFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String initialCountryCode;
  final String? Function(String?) validationFunction;
  final Function(String) onValueChange;
  final double borderCircular;
  final bool isEnabled;
  final Color filledColor;

  const PhoneFieldWidget({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.initialCountryCode,
    required this.validationFunction,
    required this.onValueChange,
    required this.borderCircular,
    required this.isEnabled,
    required this.filledColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: IntlPhoneField(
        controller: controller,
        initialCountryCode: initialCountryCode,
        enabled: isEnabled,
        decoration: InputDecoration(
          labelText: hintText,
          labelStyle: TextStyle(
            color: ColorConstants().Greytext,
            fontSize: constants.responsiveFontSize16,
            fontWeight: FontWeight.w400,
          ),
          fillColor: filledColor,
          filled: true,
          isDense: true,
          contentPadding: EdgeInsets.all(20),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              width: 0.5,
              color: ColorConstants().borderColor,
            ),
            borderRadius: BorderRadius.circular(borderCircular),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              width: 1.5,
              color: ColorConstants().borderColor,
            ),
            borderRadius: BorderRadius.circular(borderCircular),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              width: 0.5,
              color: !isEnabled ? ColorConstants().borderColor : Colors.black12,
            ),
            borderRadius: BorderRadius.circular(borderCircular),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              width: 1.5,
              color: ColorConstants().errorColor,
            ),
            borderRadius: BorderRadius.circular(borderCircular),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              width: 1.50,
              color: ColorConstants().errorColor,
            ),
            borderRadius: BorderRadius.circular(borderCircular),
          ),
        ),
        validator: (phone) => validationFunction(phone?.number),
        onChanged: (phone) => onValueChange(phone.completeNumber),
      ),
    );
  }
}
