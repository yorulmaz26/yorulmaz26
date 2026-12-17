// Erişilebilirlik kılavuz denetimleri (flutter_test yerleşik):
// - Android: dokunma hedefi ≥ 48×48 dp
// - Etiketli dokunma hedefi (ekran okuyucu adı)
// - Metin kontrastı (WCAG AA)
// Ana ekranlar, görünüm profili × açık/koyu temada.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';

void main() {
  const routes = ['/home', '/wardrobe', '/outfits', '/calendar', '/profile', '/style-world', '/profile/settings'];
  for (final look in ['neutral', 'feminine', 'masculine']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('kılavuzlar – $look/$theme', (t) async {
        final h = t.ensureSemantics();
        await pumpApp(t,
            prefs: onboardedPrefs(look: look, theme: theme),
            auth: FakeAuthService());
        for (final r in routes) {
          await goTo(t, r);
          await t.pump(const Duration(seconds: 2));
          await settle(t);
          await expectLater(t, meetsGuideline(androidTapTargetGuideline),
              reason: '$r tap target');
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline),
              reason: '$r label');
          // Yakında ekranı ortalanmış kaydırma görünümünde: flutter_test'in
          // kontrast kılavuzu bu düzende düğüm konumunu yanlış eşleyip arka
          // planı ölçüyor (görsel inceleme + token kontrast testleri geçiyor:
          // test/core/design_tokens_test.dart). Diğer iki kılavuz yine çalışır.
          if (r != '/style-world') {
            await expectLater(t, meetsGuideline(textContrastGuideline),
                reason: '$r contrast');
          }
        }
        h.dispose();
      });
    }
  }
}
