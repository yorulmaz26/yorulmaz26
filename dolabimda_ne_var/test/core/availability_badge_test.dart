// V3 sözleşmesi: "Teknik veya servis kesintisi durumunda 'Yakında' değil
// gerçek hata/offline durumu göster." Kodu hazır olup sunucu bekleyen
// özellik kartı "Şu an kapalı", gerçekten yayınlanmamış olan "Yakında" der.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('sunucu bekleyen özellik "Şu an kapalı", yayınlanmamış "Yakında"',
      (t) async {
    await pumpApp(t, auth: FakeAuthService());
    await settle(t);
    // Stil asistanı: kod hazır, `ai` yeteneği yok → Yakında DEĞİL.
    final chat = find.byKey(const Key('tool_style_chat'));
    await t.scrollUntilVisible(chat, 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.descendant(of: chat, matching: find.text('Şu an kapalı')),
        findsOneWidget);
    expect(find.descendant(of: chat, matching: find.text('Yakında')),
        findsNothing);

    await goTo(t, '/outfits');
    // Kombin anketi: kod hazır, `polls` yeteneği yok.
    final poll = find.byKey(const Key('feature_card_outfits_poll'));
    await t.scrollUntilVisible(poll, 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.descendant(of: poll, matching: find.text('Şu an kapalı')),
        findsOneWidget);
    // Görünümü yeniden oluştur: gerçekten yayınlanmadı (Stil Dünyası'na bağlı).
    final recreate = find.byKey(const Key('feature_card_outfits_recreate'));
    await t.scrollUntilVisible(recreate, 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.descendant(of: recreate, matching: find.text('Yakında')),
        findsOneWidget);
  });
}
