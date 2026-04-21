import 'package:flutter/material.dart';

class CustomPageRoute extends PageRouteBuilder {
  final Widget child;

  // ignore: use_super_parameters
  CustomPageRoute({
    required this.child,
    dynamic settings,
  }) : super(
            pageBuilder: (context, animation, secondaryAnimation) => child,
            settings: settings);
  // transitionDuration: Duration(seconds: 1),

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(animation),
          child: child);
}
