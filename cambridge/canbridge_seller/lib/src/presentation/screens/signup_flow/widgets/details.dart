import '/src/core/color_constants.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../widgets/languages.dart';
import '../../../widgets/location_search_text_field.dart';

class DetailsWidget extends StatefulWidget {
  DetailsWidget(
      {super.key,
      required this.controller,
      required this.languages,
      required this.removeLanguage,
      required this.addLanguage,
      required this.GetLat,
      required this.GetLong,
      required this.Adress,
      required this.selectLanguage});

  List<String> languages;

  final controller;
  Function() addLanguage;
  Function(int) removeLanguage;
  Function(String) GetLat;
  Function(String) GetLong;
  Function(String) Adress;

  Function(String, int) selectLanguage;

  @override
  State<DetailsWidget> createState() => _DetailsWidgetState();
}

class _DetailsWidgetState extends State<DetailsWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(
              left: constants.responsivePadding20,
              right: constants.responsivePadding20),
          child: Text(
            "Current Location",
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: constants.responsiveFontSize14),
          ),
        ),
        LocationSearchTextFieldWidget(
          Adress: widget.Adress,
          GetLat: widget.GetLat,
          GetLong: widget.GetLong,
          controller: widget.controller,
          isEnabled: true,
          filledColor: ColorConstants().thirdColor,
        ),
        Container(
          margin: EdgeInsets.only(
              left: constants.responsivePadding20,
              right: constants.responsivePadding20,
              top: constants.responsivePadding15),
          child: Row(
            children: [
              Text(
                "Languages",
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: constants.responsiveFontSize14),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  widget.addLanguage();
                  setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.all(constants.responsivePadding5),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: ColorConstants().primaryColor),
                  child: Icon(
                    Icons.add,
                    color: ColorConstants().screenColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        for (int index = 0; index < widget.languages.length; index++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (index > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.only(left: constants.responsivePadding20),
                      child: Text(
                        "Language",
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: constants.responsiveFontSize14),
                      ),
                    ),
                    /*  Container(
                      margin: const EdgeInsets.only(top: 8, bottom: 8),
                      padding:
                          EdgeInsets.only(right: constants.responsivePadding20),
                      child: InkWell(
                        onTap: () {
                          widget.removeLanguage(index);
                          setState(() {});
                        },
                        child: Container(
                          padding: EdgeInsets.all(constants.responsivePadding5),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: ColorConstants().primaryColor),
                          child: Icon(
                            Icons.remove,
                            color: ColorConstants().screenColor,
                          ),
                        ),
                      ),
                    ),*/
                  ],
                ),
              LanguagesWidget(
                onLanguageSelected: (lang) {
                  widget.selectLanguage(lang, index);
                },
                value: widget.languages[index],
              )
            ],
          ),
        const SizedBox(
          height: 40,
        ),
      ],
    );
  }
}
