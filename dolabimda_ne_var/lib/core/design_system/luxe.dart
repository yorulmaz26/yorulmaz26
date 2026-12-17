import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Uygulama zemini: paletin arka plan rengi korunarak çok hafif sıcak geçiş,
/// köşede yumuşak altın ışıltı ve logodaki altın kavislere gönderme yapan
/// ince çizgiler. Yalnızca süs; metin ve kontrast paletten gelir.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});
  final Widget child;

  /// Yalnız testler: flutter_test'in kontrast kılavuzu kutudaki en sık iki
  /// rengi metin/zemin sayar; ton geçişinde ikisi de zemin çıkar. Kılavuz
  /// testleri düz zeminle çalışır; geçişin en uç tonlarına karşı metin
  /// kontrastı ayrıca sayısal olarak test edilir (backdrop_contrast_test).
  static bool debugPlain = false;

  /// Zeminin alt ucundaki ton (en koyu/en sıcak nokta).
  static Color bottomTone(AppPalette p) => p.brightness == Brightness.dark
      ? Color.lerp(p.background, const Color(0xFF000000), 0.22)!
      : Color.lerp(p.background, p.accent, 0.07)!;

  /// Altın ışıltının en yoğun olduğu nokta (arka plan + vurgu karışımı).
  static Color glowTone(AppPalette p) => Color.alphaBlend(
      p.accent.withValues(
          alpha: p.brightness == Brightness.dark ? _glowDark : _glowLight),
      p.background);

  static const _glowLight = 0.16;
  static const _glowDark = 0.10;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    final dark = p.brightness == Brightness.dark;
    if (debugPlain) return ColoredBox(color: p.background, child: child);
    final bottom = bottomTone(p);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.background, bottom],
        ),
      ),
      child: CustomPaint(
        painter: _BackdropPainter(accent: p.accent, dark: dark),
        isComplex: true,
        child: child,
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({required this.accent, required this.dark});
  final Color accent;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    final glow = dark ? AppBackdrop._glowDark : AppBackdrop._glowLight;
    // Sağ üst köşede altın ışıltı.
    final r1 = math.max(w, h) * 0.55;
    final c1 = Offset(w * 1.02, -h * 0.02);
    canvas.drawCircle(
      c1,
      r1,
      Paint()
        ..shader = RadialGradient(colors: [
          accent.withValues(alpha: glow),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: c1, radius: r1)),
    );
    // Sol altta daha zayıf ikinci ışıltı.
    final r2 = math.max(w, h) * 0.45;
    final c2 = Offset(-w * 0.1, h * 1.02);
    canvas.drawCircle(
      c2,
      r2,
      Paint()
        ..shader = RadialGradient(colors: [
          accent.withValues(alpha: glow * 0.5),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: c2, radius: r2)),
    );
    // Logodaki altın kavislere gönderme: iki ince, uçlarda sönen çizgi.
    final lineAlpha = dark ? 0.30 : 0.38;
    final shader = LinearGradient(colors: [
      accent.withValues(alpha: 0),
      accent.withValues(alpha: lineAlpha),
      accent.withValues(alpha: lineAlpha * 0.6),
    ], stops: const [0, 0.55, 1])
        .createShader(Rect.fromLTWH(w * 0.35, 0, w * 0.65, h * 0.2));
    final stroke = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final (dy, width) in [(0.0, 1.2), (h * 0.018, 0.8)]) {
      final path = Path()
        ..moveTo(w * 0.38, -2)
        ..quadraticBezierTo(w * 0.70, h * 0.085 + dy, w + 4, h * 0.11 + dy);
      canvas.drawPath(path, stroke..strokeWidth = width);
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.accent != accent || old.dark != dark;
}

/// Her sayfayı kendi zeminiyle saran geçiş: sayfalar opak kalır, geçişte
/// alttaki sayfa görünmez; asıl animasyon [inner]'a bırakılır.
class BackdropPageTransitionsBuilder extends PageTransitionsBuilder {
  const BackdropPageTransitionsBuilder(this.inner);
  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
          Animation<double> animation, Animation<double> secondary,
          Widget child) =>
      inner.buildTransitions(
          route, context, animation, secondary, AppBackdrop(child: child));
}

/// Alt sekme ikonları: logonun ince, yuvarlak uçlu çizgi diliyle çizilir.
enum TabGlyph { home, wardrobe, outfits, styleWorld, profile }

class TabGlyphIcon extends StatelessWidget {
  const TabGlyphIcon(this.glyph,
      {super.key,
      required this.selected,
      required this.color,
      required this.fill,
      this.size = 26});
  final TabGlyph glyph;
  final bool selected;
  final Color color;
  final Color fill;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _GlyphPainter(glyph, selected, color, fill),
        ),
      );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.selected, this.color, this.fill);
  final TabGlyph glyph;
  final bool selected;
  final Color color;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 1.8 : 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solid = Paint()..color = fill;
    final dot = Paint()..color = color;

    switch (glyph) {
      case TabGlyph.home:
        final body = Path()
          ..moveTo(5.5, 10)
          ..lineTo(5.5, 19.5)
          ..quadraticBezierTo(5.5, 20.5, 6.5, 20.5)
          ..lineTo(17.5, 20.5)
          ..quadraticBezierTo(18.5, 20.5, 18.5, 19.5)
          ..lineTo(18.5, 10)
          ..lineTo(12, 4.6)
          ..close();
        if (selected) canvas.drawPath(body, solid);
        canvas.drawPath(
            Path()
              ..moveTo(3.2, 11.4)
              ..lineTo(12, 3.8)
              ..lineTo(20.8, 11.4),
            line);
        canvas.drawPath(
            Path()
              ..moveTo(5.5, 10)
              ..lineTo(5.5, 19.5)
              ..quadraticBezierTo(5.5, 20.5, 6.5, 20.5)
              ..lineTo(17.5, 20.5)
              ..quadraticBezierTo(18.5, 20.5, 18.5, 19.5)
              ..lineTo(18.5, 10),
            line);
        // Kemerli kapı.
        canvas.drawPath(
            Path()
              ..moveTo(10, 20.5)
              ..lineTo(10, 16)
              ..arcToPoint(const Offset(14, 16),
                  radius: const Radius.circular(2))
              ..lineTo(14, 20.5),
            line);
      case TabGlyph.wardrobe:
        // Logodaki iki kapaklı dolap.
        final r = RRect.fromLTRBR(4.8, 3.2, 19.2, 19.4, const Radius.circular(2));
        if (selected) canvas.drawRRect(r, solid);
        canvas.drawRRect(r, line);
        canvas.drawLine(const Offset(12, 3.2), const Offset(12, 19.4), line);
        canvas.drawLine(const Offset(10.2, 9.8), const Offset(10.2, 12.6), line);
        canvas.drawLine(const Offset(13.8, 9.8), const Offset(13.8, 12.6), line);
        canvas.drawLine(const Offset(6.8, 19.4), const Offset(6.8, 21), line);
        canvas.drawLine(const Offset(17.2, 19.4), const Offset(17.2, 21), line);
      case TabGlyph.outfits:
        // Askı ve üzerinde elbise.
        final dress = Path()
          ..moveTo(9, 11.6)
          ..lineTo(10.2, 14.4)
          ..lineTo(7, 20.6)
          ..lineTo(17, 20.6)
          ..lineTo(13.8, 14.4)
          ..lineTo(15, 11.6);
        if (selected) canvas.drawPath(Path.from(dress)..close(), solid);
        canvas.drawPath(dress, line);
        canvas.drawLine(const Offset(10.2, 14.4), const Offset(13.8, 14.4), line);
        canvas.drawPath(
            Path()
              ..moveTo(10.3, 4.6)
              ..arcToPoint(const Offset(12, 3),
                  radius: const Radius.circular(1.7))
              ..arcToPoint(const Offset(12.6, 6.1),
                  radius: const Radius.circular(1.7))
              ..lineTo(12, 7.2)
              ..lineTo(3.4, 11.6)
              ..lineTo(20.6, 11.6)
              ..lineTo(12, 7.2),
            line);
      case TabGlyph.styleWorld:
        // Logodaki dört köşeli parıltı ve yörünge.
        final star = _sparkle(const Offset(11.2, 12.8), 6.4);
        if (selected) canvas.drawPath(star, solid);
        canvas.drawPath(star, line);
        canvas.drawPath(_sparkle(const Offset(18.6, 5.4), 2.6), dot);
        canvas.drawArc(Rect.fromCircle(center: const Offset(12, 12), radius: 9.4),
            math.pi * 0.62, math.pi * 0.86, false, line);
      case TabGlyph.profile:
        final head = Rect.fromCircle(center: const Offset(12, 8.2), radius: 3.9);
        final body = Path()
          ..moveTo(4.6, 20.4)
          ..cubicTo(5.2, 16, 8.2, 14, 12, 14)
          ..cubicTo(15.8, 14, 18.8, 16, 19.4, 20.4)
          ..close();
        if (selected) {
          canvas.drawOval(head, solid);
          canvas.drawPath(body, solid);
        }
        canvas.drawOval(head, line);
        canvas.drawPath(body, line);
    }
  }

  static Path _sparkle(Offset c, double r) {
    final k = r * 0.22;
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
  }

  @override
  bool shouldRepaint(_GlyphPainter o) =>
      o.glyph != glyph ||
      o.selected != selected ||
      o.color != color ||
      o.fill != fill;
}

/// Alt sekme çubuğu: düz yüzey, üstte uçlarda sönen ince altın çizgi,
/// seçili sekmede küçük altın gösterge, dolgulu ikon ve kalın etiket.
/// Altın yalnızca süs olarak kullanılır; etiketler metin renginde kalır.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<({Key key, TabGlyph glyph, String label})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final p = tokens.palette;
    final dark = p.brightness == Brightness.dark;
    final text = Theme.of(context).textTheme.labelSmall;
    final duration = tokens.motion(AppMotion.medium);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        // Açık temada ayrım altın çizgiyle yeterli; gölge yalnız koyu temada.
        boxShadow: [
          if (dark)
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  p.accent.withValues(alpha: 0),
                  p.accent.withValues(alpha: dark ? 0.55 : 0.7),
                  p.accent.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _BarItem(
                      key: items[i].key,
                      glyph: items[i].glyph,
                      label: items[i].label,
                      index: i,
                      count: items.length,
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
                      palette: p,
                      style: text,
                      duration: duration,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    super.key,
    required this.glyph,
    required this.label,
    required this.index,
    required this.count,
    required this.selected,
    required this.onTap,
    required this.palette,
    required this.style,
    required this.duration,
  });

  final TabGlyph glyph;
  final String label;
  final int index;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final AppPalette palette;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final fg = selected ? p.textPrimary : p.textSecondary;
    final fill = p.accent.withValues(
        alpha: p.brightness == Brightness.dark ? 0.45 : 0.32);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      hint: MaterialLocalizations.of(context).tabLabel(
          tabIndex: index + 1, tabCount: count),
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onTap,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          splashColor: p.accent.withValues(alpha: 0.12),
          highlightColor: p.accent.withValues(alpha: 0.06),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  width: selected ? 22 : 0,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 7),
                TabGlyphIcon(glyph, selected: selected, color: fg, fill: fill),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: style?.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
