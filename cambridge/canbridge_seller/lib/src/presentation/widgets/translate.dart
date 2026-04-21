import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:canbridge_seller_clean/src/core/translations.dart';
import 'package:canbridge_seller_clean/src/presentation/provider/screen_provider.dart';

class Translate extends ConsumerWidget {
  final String textKey;
  final TextStyle? style;

  const Translate({
    super.key,
    required this.textKey,
    this.style,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageCode = ref.watch(languageNotifierProvider);
    final translatedText = AppTranslations.get(textKey, languageCode);
    
    return Text(
      translatedText,
      style: style,
    );
  }
}

String tr(String textKey, String languageCode) {
  return AppTranslations.get(textKey, languageCode);
}
