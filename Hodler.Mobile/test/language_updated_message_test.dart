import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/settings/presentation/pages/language_page.dart';

/// The confirmation is shown right after the switch, while the page's own
/// localizations still belong to the previous locale. It must be worded in the
/// language the user picked, not the one they left.
void main() {
  test('confirms in the newly selected language', () {
    expect(languageUpdatedMessage('en'), 'Language updated successfully');
    expect(languageUpdatedMessage('de'), 'Sprache erfolgreich aktualisiert');
    expect(languageUpdatedMessage('es'), 'Idioma actualizado correctamente');
    expect(languageUpdatedMessage('ar'), 'تم تحديث اللغة بنجاح');
    expect(languageUpdatedMessage('fa'), 'زبان با موفقیت به‌روزرسانی شد');
  });

  test('falls back to English for an unsupported language code', () {
    expect(languageUpdatedMessage('xx'), 'Language updated successfully');
  });
}
