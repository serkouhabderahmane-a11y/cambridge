import 'package:flutter/material.dart';

class CoverWidget extends StatelessWidget {
  CoverWidget({super.key, required this.child});

  Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
        child: Stack(
          children: [
            child
          ],
        ),
      ),
    );
  }
}
