import 'package:canbridge_seller_clean/src/data/models/order_details.dart';

import '/src/core/color_constants.dart';
import 'package:flutter/material.dart';

class CheckTermsAndConditionWidget extends StatefulWidget {
  TermsAndConditions TermsAndCondition;
  bool? state;
  CheckTermsAndConditionWidget(
      {super.key, required this.TermsAndCondition, this.state});

  @override
  State<CheckTermsAndConditionWidget> createState() =>
      _CheckTermsAndConditionWidgetState();
}

class _CheckTermsAndConditionWidgetState
    extends State<CheckTermsAndConditionWidget> {
  bool? isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Checkbox(
            isError: true,
            tristate: false,
            value: widget.state != true
                ? widget.TermsAndCondition.isAccepted == 1
                : true,
            onChanged: (bool? value) {
              setState(() {
                if (widget.TermsAndCondition.isAccepted == 1) {
                  widget.TermsAndCondition.isAccepted = 0;
                } else {
                  widget.TermsAndCondition.isAccepted = 1;
                }
              });
            },
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.7,
            child: Text(
              widget.TermsAndCondition.description ?? "",
              style: TextStyle(color: ColorConstants().secondaryColor),
            ),
          )
        ],
      ),
    );
  }
}
