import 'package:flutter/material.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class TextButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback function;
  final double buttonWidth;
  final double fontSize;
  final double padding;
  final bool hasShadow;
  final bool isFilled;
  final Color buttonColor;
  final bool? margin;
  final Color? backgroundColor; // Customizable background color
  final Color? borderColor; // Customizable border color
  final Color? textColor; // Customizable text color
  final IconData? icon; // Optional icon parameter
  final double borderCircular; // Match with TextFieldWidget border

  const TextButtonWidget({
    super.key,
    required this.text,
    required this.function,
    required this.buttonWidth,
    required this.fontSize,
    required this.padding,
    required this.hasShadow,
    required this.isFilled,
    required this.buttonColor,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.icon,
    this.borderCircular = 28.0, // Default border same as TextFieldWidget
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: function,
      child: Container(
        width: buttonWidth,
        margin: EdgeInsets.only(
          left: margin == true ? 0 : constants.responsivePadding20,
          right: margin == true ? 0 : constants.responsivePadding20,
        ),
        padding: EdgeInsets.all(padding),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isFilled
              ? buttonColor
              : backgroundColor ?? ColorConstants().screenColor,
          border: Border.all(
            color: borderColor ??
                (isFilled ? Colors.transparent : ColorConstants().borderColor),
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(borderCircular),
          boxShadow: hasShadow
              ? [
                  BoxShadow(
                    color: buttonColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: FittedBox(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon,
                    color: textColor ?? Colors.white, size: fontSize + 2),
              if (icon != null) const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: textColor ?? (isFilled ? Colors.white : buttonColor),
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TextFieldLikeContainer extends StatelessWidget {
  final String text;
  final String hintText;
  final bool hasError;
  final Function()? onTap;
  final String assetImageSelected;
  final double borderCircular;
  final Color filledColor;
  final double textFieldWidth;

  const TextFieldLikeContainer({
    super.key,
    required this.text,
    required this.hintText,
    required this.onTap,
    required this.assetImageSelected,
    required this.borderCircular,
    required this.filledColor,
    required this.textFieldWidth,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = text.isNotEmpty;

    return Container(
      width: textFieldWidth,
      margin: EdgeInsets.symmetric(
        horizontal: constants.responsivePadding20,
      ),
      decoration: BoxDecoration(
        color: filledColor,
        borderRadius: BorderRadius.circular(borderCircular),
        border: Border.all(
          color: hasError
              ? ColorConstants().errorColor
              : ColorConstants().borderColor,
          width: hasError ? 1.5 : 0.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderCircular),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              if (isSelected) ...[
                Image.asset(
                  assetImageSelected,
                  width: 24,
                  height: 24,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  isSelected ? text : hintText,
                  style: TextStyle(
                    fontSize: constants.responsiveFontSize16,
                    fontWeight: FontWeight.w400,
                    color:
                        isSelected ? Colors.black : ColorConstants().Greytext,
                  ),
                ),
              ),
              //  const Icon(Icons.keyboard_arrow_down),
            ],
          ),
        ),
      ),
    );
  }
}
