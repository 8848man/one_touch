import 'package:flutter/services.dart';

import '../../../core/domain/album_rules.dart';

/// Stops album name input at [kMaxAlbumNameUnits] (한글 2, English 1).
///
/// While the keyboard is still composing (Korean/Japanese IME) the text may
/// briefly go over; it is cut as soon as the syllable is finished, so the
/// IME is never interrupted mid-syllable.
class AlbumNameFormatter extends TextInputFormatter {
  const AlbumNameFormatter({this.maxUnits = kMaxAlbumNameUnits});

  final int maxUnits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (nameUnits(newValue.text) <= maxUnits) return newValue;
    final composing = newValue.composing;
    if (composing.isValid && !composing.isCollapsed) return newValue;
    final text = takeUnits(newValue.text, maxUnits);
    final offset = newValue.selection.baseOffset.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
