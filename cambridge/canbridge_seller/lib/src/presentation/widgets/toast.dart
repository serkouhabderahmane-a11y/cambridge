import 'package:flutter/material.dart';
import 'package:motion_toast/motion_toast.dart';
import 'package:motion_toast/resources/arrays.dart';
import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/errors.dart';

void toastWidget({required bool isError, required String message}) {
  if (isError) {
    final context = navigatorKey.currentState?.overlay?.context;
    if (context != null) {
      showErrorPopup(context, title: 'Error', message: message);
    }
    return;
  }

  final toastContext = navigatorKey.currentState?.overlay?.context;

  if (toastContext == null) {
    debugPrint("toastWidget: No available context!");
    return;
  }

  final textStyle = const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
    fontSize: 15,
  );

  MotionToast.success(
    title: Text("Success", style: textStyle),
    description: Text(
      message,
      style: textStyle,
      softWrap: true,
      maxLines: null,
      overflow: TextOverflow.visible,
    ),
    animationType: AnimationType.slideInFromBottom,
    toastDuration: const Duration(seconds: 3),
    toastAlignment: Alignment.bottomCenter,
    borderRadius: 14,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    dismissable: true,
    enableAnimation: true,
    displayBorder: true,
  ).show(toastContext);
}
