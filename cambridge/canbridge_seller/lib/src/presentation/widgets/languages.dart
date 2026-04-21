import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/main.dart';
import 'package:flutter/material.dart';

import '../../core/color_constants.dart';
import '../../core/translations.dart';
import '../provider/screen_provider.dart';

class LanguagesWidget extends ConsumerStatefulWidget {
  LanguagesWidget({
    super.key,
    required this.onLanguageSelected,
    required this.value,
  });

  final Function(String) onLanguageSelected;
  final String value;

  @override
  ConsumerState<LanguagesWidget> createState() => _LanguagesWidgetState();
}

class _LanguagesWidgetState extends ConsumerState<LanguagesWidget> {
  final TextEditingController languageController = TextEditingController();
  List<String> selectedLanguages = [];

  String _tr(String key) {
    final lang = ref.watch(languageNotifierProvider);
    return AppTranslations.get(key, lang);
  }

  @override
  void initState() {
    super.initState();

    print("=== LanguagesWidget initState() ===");
    print("Incoming widget.value: '${widget.value}'");

    // Put incoming string into the text field
    languageController.text = widget.value;

    // Convert "English, Arabic, French" → ["English","Arabic","French"]
    if (widget.value.isNotEmpty) {
      selectedLanguages = widget.value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    print("Parsed selectedLanguages: $selectedLanguages");
    print("====================================");
  }

  @override
  void didUpdateWidget(covariant LanguagesWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    print("didUpdateWidget called");
    print("Old value: ${oldWidget.value}");
    print("New value: ${widget.value}");

    if (widget.value != oldWidget.value) {
      // update the text field with new value
      languageController.text = widget.value;

      selectedLanguages = widget.value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLanguageBottomSheet(context),
      child: TextFieldWidget(
        hintText: _tr('select_preferred_languages'),
        controller: languageController,
        isPassword: false,
        validationFunction: _basicValidation,
        textInputType: TextInputType.text,
        textFieldWidth: MediaQuery.of(context).size.width,
        onValueChange: (value) {},
        maxLines: 1,
        borderCircular: 10,
        icon: Icon(Icons.language, color: ColorConstants().primaryColor),
        showIcon: true,
        isEnabled: false,
        filledColor: ColorConstants().screenColor,
      ),
    );
  }

  String? _basicValidation(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  void _showLanguageBottomSheet(BuildContext context) {
    List<String> languages = ['English', 'French', 'Arabic'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateBottomSheet) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _tr('select_preferred_languages'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                ...languages.map((lang) {
                  final isSelected = selectedLanguages.contains(lang);

                  return GestureDetector(
                    onTap: () {
                      setStateBottomSheet(() {});
                      setState(() {
                        if (isSelected) {
                          selectedLanguages.remove(lang);
                        } else {
                          selectedLanguages.add(lang);
                        }

                        print("Tapped: $lang");
                        print("Current selectedLanguages: $selectedLanguages");
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(lang, style: const TextStyle(fontSize: 16)),
                          const Spacer(),
                          Container(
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
                            width: 24,
                            height: 24,
                            child: isSelected
                                ? Icon(Icons.check,
                                    size: 16,
                                    color: ColorConstants().primaryColor)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 20),
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () {
                    final selected = selectedLanguages.join(', ');

                    print("Final selectedLanguages: $selected");

                    // Update text field
                    languageController.text = selected;

                    // Callback to parent
                    widget.onLanguageSelected(selected);

                    Navigator.pop(context);
                  },
                  text: _tr('confirm'),
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          );
        });
      },
    );
  }
}
