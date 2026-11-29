part of '../header_skins.dart';

// ============ 社区荣誉典藏皮肤（对标「冬日手记」日夜动态版画） ============
//
// 1. 青灯刻木 (`community_woodblock_lamp`) — 代码贡献者限定（筑巢者 / 核心工蜂）
// 2. 松间采蜜 (`community_honey_jar`)      — 捐赠支持者限定（暖心 / 黄金 / 守护者）
// 3. 星野归巢 (`community_starlit_hive`)   — 双重共创者 / 作者典藏
//
// 架构特点：
// - 全屏版画原图 + 底部自然羽化过渡到宣纸/深色底
// - 暗黑模式采用与冬日手记一致的「冷暗降明度底图 + 暖光焦点局部留光」双层合成
// - 轻量单 AnimationController 驱动柔和微动效（尊重减弱动态效果与动画开关）
// - 56dp 悬浮底栏微缩插画（景物避开 5 枚等宽图标，落于缝隙与两端）

class _CommunitySkinSpec {
  const _CommunitySkinSpec({
    required this.id,
    required this.assetPath,
    required this.paperDay,
    required this.paperNight,
    required this.accentDay,
    required this.accentNight,
    required this.washNight,
    required this.focalEllipses,
    required this.keepOpacity,
  });

  final String id;
  final String assetPath;
  final Color paperDay;
  final Color paperNight;
  final Color accentDay;
  final Color accentNight;
  final Color washNight;
  final List<_FocalSpot> focalEllipses;
  final double keepOpacity;
}

class _FocalSpot {
  const _FocalSpot(this.cx, this.cy, this.rx, this.ry, {this.peak = 1.0});
  final double cx, cy, rx, ry, peak;
}

const _kWoodblockLampSpec = _CommunitySkinSpec(
  id: 'community_woodblock_lamp',
  assetPath: 'assets/community_skins/woodblock_lamp.jpg',
  paperDay: Color(0xFFE3EBEE),
  paperNight: Color(0xFF16212C),
  accentDay: Color(0xFF2E7D78),
  accentNight: Color(0xFF7ED4CC),
  washNight: Color(0xFF1B314A),
  focalEllipses: [
    _FocalSpot(0.75, 0.30, 0.28, 0.34, peak: 1.0),
    _FocalSpot(0.69, 0.76, 0.32, 0.26, peak: 0.9),
  ],
  keepOpacity: 0.94,
);

const _kHoneyJarSpec = _CommunitySkinSpec(
  id: 'community_honey_jar',
  assetPath: 'assets/community_skins/honey_jar.jpg',
  paperDay: Color(0xFFF5EAD8),
  paperNight: Color(0xFF281E18),
  accentDay: Color(0xFFB46914),
  accentNight: Color(0xFFF3BE6D),
  washNight: Color(0xFF4E301D),
  focalEllipses: [
    _FocalSpot(0.70, 0.62, 0.24, 0.30, peak: 1.0),
    _FocalSpot(0.59, 0.52, 0.12, 0.16, peak: 0.88),
  ],
  keepOpacity: 0.96,
);

const _kStarlitHiveSpec = _CommunitySkinSpec(
  id: 'community_starlit_hive',
  assetPath: 'assets/community_skins/starlit_hive.jpg',
  paperDay: Color(0xFFE3ECEF),
  paperNight: Color(0xFF14222F),
  accentDay: Color(0xFF2D6373),
  accentNight: Color(0xFF8FD2D8),
  washNight: Color(0xFF152B42),
  focalEllipses: [
    _FocalSpot(0.79, 0.58, 0.18, 0.22, peak: 1.0),
    _FocalSpot(0.46, 0.24, 0.42, 0.20, peak: 0.65),
  ],
  keepOpacity: 0.96,
);

_CommunitySkinSpec? _communitySpecFor(String id) => switch (id) {
      'community_woodblock_lamp' => _kWoodblockLampSpec,
      'community_honey_jar' => _kHoneyJarSpec,
      'community_starlit_hive' => _kStarlitHiveSpec,
      _ => null,
    };

bool isCommunitySkinId(String id) => _communitySpecFor(id) != null;

List<Color>? _communityPageColors(String id, bool dark) {
  final spec = _communitySpecFor(id);
  if (spec == null) return null;
  if (dark) {
    final mid = Color.lerp(spec.paperNight, const Color(0xFF14181E), 0.45)!;
    return [spec.paperNight, mid, const Color(0xFF121519)];
  }
  final mid = Color.lerp(spec.paperDay, const Color(0xFFFAF9F5), 0.52)!;
  return [spec.paperDay, mid, const Color(0xFFFAF9F5)];
}

/// 暗黑降明度与增强对比度的 ColorMatrix（等效 CSS brightness(0.40) contrast(1.12)）。
const List<double> _kNightGradeMatrix = <double>[
  0.44, 0, 0, 0, -14,
  0, 0.44, 0, 0, -14,
  0, 0, 0.46, 0, -10,
  0, 0, 0, 1, 0,
];

class _CommunityArtworkScene extends StatelessWidget {
  const _CommunityArtworkScene({
    required this.spec,
    required this.isDark,
    required this.isPageScene,
  });

  final _CommunitySkinSpec spec;
  final bool isDark;
  final bool isPageScene;

  Widget _imagePlate() => Image.asset(
        spec.assetPath,
        fit: BoxFit.cover,
        alignment: isPageScene
            ? const Alignment(0, 0.22)
            : const Alignment(0, 0.12),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => ColoredBox(
          color: isDark ? spec.paperNight : spec.paperDay,
        ),
      );

  @override
  Widget build(BuildContext context) {
    Widget artwork = Stack(
      fit: StackFit.expand,
      children: [
        if (!isDark)
          _imagePlate()
        else ...[
          ColorFiltered(
            colorFilter: const ColorFilter.matrix(_kNightGradeMatrix),
            child: _imagePlate(),
          ),
          ColoredBox(color: spec.washNight.withValues(alpha: 0.34)),
          Opacity(
            opacity: spec.keepOpacity,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => _buildFocalMaskShader(rect, spec),
              child: _imagePlate(),
            ),
          ),
        ],
        _AnimSkinShell(
          seconds: 10,
          staticFrame: 0.38,
          painterFor: (anim) => _CommunityAmbientPainter(
            specId: spec.id,
            isDark: isDark,
            anim: anim,
          ),
        ),
      ],
    );

    if (!isPageScene) {
      return artwork;
    }

    // 整页模式：上半区 360pt 完整展现版画，底部柔和羽化融入纸面
    return LayoutBuilder(builder: (context, box) {
      final sceneHeight = math.min(box.maxHeight, 376.0);
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: box.maxWidth,
          height: sceneHeight,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                Colors.white,
                Color(0x99FFFFFF),
                Colors.transparent,
              ],
              stops: [0.0, 0.62, 0.84, 1.0],
            ).createShader(rect),
            child: artwork,
          ),
        ),
      );
    });
  }

  Shader _buildFocalMaskShader(Rect rect, _CommunitySkinSpec spec) {
    final main = spec.focalEllipses.first;
    final center = Alignment(main.cx * 2 - 1, main.cy * 2 - 1);
    final radius = math.max(main.rx, main.ry) * 1.45;
    return RadialGradient(
      center: center,
      radius: radius,
      colors: [
        Colors.white.withValues(alpha: main.peak),
        Colors.white.withValues(alpha: main.peak * 0.78),
        Colors.transparent,
      ],
      stops: const [0.0, 0.48, 1.0],
    ).createShader(rect);
  }
}

/// 三款典藏皮肤的轻量柔和微动效画笔。
class _CommunityAmbientPainter extends CustomPainter {
  _CommunityAmbientPainter({
    required this.specId,
    required this.isDark,
    required this.anim,
  }) : super(repaint: anim);

  final String specId;
  final bool isDark;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = anim.value;
    final w = size.width;
    final h = size.height;

    if (specId == 'community_woodblock_lamp') {
      // 暖灯呼吸光晕 + 光柱中缓缓升腾的细微金尘
      final breath = 0.5 + 0.5 * math.sin(t * math.pi * 2);
      final glowCenter = Offset(w * 0.74, h * 0.40);
      final glowR = math.max(w, h) * 0.34;
      canvas.drawCircle(
        glowCenter,
        glowR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFD67A)
                  .withValues(alpha: (isDark ? 0.24 : 0.16) + breath * 0.10),
              const Color(0xFFFFBA4A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: glowCenter, radius: glowR)),
      );
      const motes = [
        (0.64, 0.72, 1.8, 0.00),
        (0.71, 0.66, 1.5, 0.22),
        (0.68, 0.78, 2.0, 0.45),
        (0.76, 0.62, 1.4, 0.68),
        (0.61, 0.75, 1.3, 0.84),
      ];
      for (final (fx, fy, r, phase) in motes) {
        final p = (t + phase) % 1.0;
        final op = (p < 0.2 ? p / 0.2 : (p > 0.8 ? (1 - p) / 0.2 : 1.0))
            .clamp(0.0, 1.0);
        final pos = Offset(w * fx - p * 8, h * fy - p * h * 0.18);
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color =
                const Color(0xFFFFE8A3).withValues(alpha: op * (isDark ? 0.75 : 0.55)),
        );
      }
      return;
    }

    if (specId == 'community_honey_jar') {
      // 琥珀蜜罐柔光呼吸 + 斜阳花粉漂浮
      final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);
      final jarCenter = Offset(w * 0.70, h * 0.62);
      final jarR = math.max(w, h) * 0.22;
      canvas.drawCircle(
        jarCenter,
        jarR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFC244)
                  .withValues(alpha: (isDark ? 0.24 : 0.14) + pulse * 0.10),
              const Color(0xFFF0941A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: jarCenter, radius: jarR)),
      );
      const pollens = [
        (0.56, 0.54, 1.8, 0.10),
        (0.64, 0.48, 1.4, 0.36),
        (0.74, 0.56, 1.6, 0.62),
        (0.46, 0.42, 1.3, 0.82),
      ];
      for (final (fx, fy, r, phase) in pollens) {
        final p = (t + phase) % 1.0;
        final op = (p < 0.2 ? p / 0.2 : (p > 0.8 ? (1 - p) / 0.2 : 1.0))
            .clamp(0.0, 1.0);
        final pos = Offset(w * fx + p * 18, h * fy - p * h * 0.12);
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color =
                const Color(0xFFFFF3C4).withValues(alpha: op * (isDark ? 0.78 : 0.62)),
        );
      }
      return;
    }

    // community_starlit_hive：海青微金星雾呼吸 + 暖窗萤火 + 偶发流星
    final wave = 0.5 + 0.5 * math.sin(t * math.pi * 2);
    final auroraRect = Rect.fromLTWH(w * 0.04, h * 0.02, w * 0.68, h * 0.36);
    canvas.drawOval(
      auroraRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF7CE4D6)
                .withValues(alpha: (isDark ? 0.16 : 0.10) + wave * 0.06),
            const Color(0xFFF8D476).withValues(alpha: 0),
          ],
        ).createShader(auroraRect),
    );
    const fireflies = [
      (0.72, 0.56, 0.00),
      (0.84, 0.50, 0.34),
      (0.67, 0.64, 0.68),
    ];
    for (final (fx, fy, phase) in fireflies) {
      final angle = (t * 2 + phase) * math.pi * 2;
      final glow = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(angle));
      final pos = Offset(
        w * fx + math.cos(angle) * 7,
        h * fy + math.sin(angle * 0.5) * 6,
      );
      canvas.drawCircle(
        pos,
        6,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFE08A).withValues(alpha: glow * 0.55),
              const Color(0xFFFFE08A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: pos, radius: 6)),
      );
      canvas.drawCircle(
        pos,
        1.7,
        Paint()..color = const Color(0xFFFFF4C8).withValues(alpha: glow),
      );
    }
    // 偶发细流星（占总周期 22%）
    if (t < 0.22) {
      final p = t / 0.22;
      final alpha = math.sin(math.pi * p) * (isDark ? 0.85 : 0.60);
      final head = Offset(w * 0.14 + p * 74, h * 0.14 + p * 32);
      final tail = head - const Offset(30, 13);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFF7D6).withValues(alpha: 0),
              const Color(0xFFFFF7D6).withValues(alpha: alpha),
            ],
          ).createShader(Rect.fromPoints(tail, head))
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CommunityAmbientPainter old) =>
      old.specId != specId || old.isDark != isDark;
}

/// 56dp 悬浮底栏微缩插画装饰层（景物落于 5 项按钮缝隙与左右端头，不压图标文字）。
class _CommunityTabDeco extends StatelessWidget {
  const _CommunityTabDeco({required this.specId, required this.isDark});

  final String specId;
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimTabShell(
        seconds: 9,
        painterFor: (anim) =>
            _CommunityTabPainter(specId: specId, isDark: isDark, anim: anim),
      );
}

class _CommunityTabPainter extends CustomPainter {
  _CommunityTabPainter({
    required this.specId,
    required this.isDark,
    required this.anim,
  }) : super(repaint: anim);

  final String specId;
  final bool isDark;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);

    if (specId == 'community_woodblock_lamp') {
      final line = isDark ? const Color(0xFF82B6B8) : const Color(0xFF3A6668);
      final warm = isDark ? const Color(0xFFF7C55C) : const Color(0xFFD99326);
      final wood = isDark ? const Color(0xFF7A5C44) : const Color(0xFF9C7758);

      // 木案下缘
      canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.87)
          ..quadraticBezierTo(w * 0.5, h * 0.82, w, h * 0.86)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = wood.withValues(alpha: isDark ? 0.30 : 0.18),
      );

      // 左端迷你青瓷铜灯 + 呼吸暖光
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.035, h)
          ..lineTo(w * 0.035, h * 0.64)
          ..quadraticBezierTo(w * 0.035, h * 0.50, w * 0.058, h * 0.50),
        Paint()
          ..color = warm.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.044, h * 0.56)
          ..quadraticBezierTo(w * 0.058, h * 0.43, w * 0.074, h * 0.56)
          ..close(),
        Paint()..color = line.withValues(alpha: 0.85),
      );
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.058, h * 0.73), width: 16, height: 20),
        Paint()
          ..color =
              warm.withValues(alpha: (isDark ? 0.18 : 0.12) + pulse * 0.08),
      );

      // 缝隙 1 & 2：细卷刨花与木柄刻刀
      final curl = Paint()
        ..color = warm.withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.20, h * 0.86), width: 7, height: 6),
        0.4,
        math.pi * 1.45,
        false,
        curl,
      );
      canvas.drawLine(
        Offset(w * 0.39, h * 0.90),
        Offset(w * 0.415, h * 0.75),
        Paint()
          ..color = wood.withValues(alpha: 0.72)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(w * 0.415, h * 0.75),
        Offset(w * 0.425, h * 0.69),
        Paint()
          ..color = line.withValues(alpha: 0.85)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );

      // 右端靛墨碟
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.95, h * 0.89), width: 17, height: 6.5),
        Paint()..color = line.withValues(alpha: 0.72),
      );
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.95, h * 0.88), width: 11, height: 3.5),
        Paint()
          ..color = (isDark ? const Color(0xFF3B5284) : const Color(0xFF254057))
              .withValues(alpha: 0.88),
      );
      return;
    }

    if (specId == 'community_honey_jar') {
      final leaf = isDark ? const Color(0xFF7FA889) : const Color(0xFF4A6B53);
      final gold = isDark ? const Color(0xFFF8C954) : const Color(0xFFD48216);
      final petal = isDark ? const Color(0xFFF7EEDB) : Colors.white;

      canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.88)
          ..quadraticBezierTo(w * 0.5, h * 0.82, w, h * 0.87)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = gold.withValues(alpha: isDark ? 0.20 : 0.14),
      );

      // 左右两端小白花枝
      void blossom(double sx, double ex, double ey) {
        canvas.drawPath(
          Path()
            ..moveTo(sx, h * 0.95)
            ..quadraticBezierTo((sx + ex) / 2, h * 0.76, ex, ey),
          Paint()
            ..color = leaf.withValues(alpha: 0.78)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        canvas.drawCircle(
            Offset(ex, ey), 3.4, Paint()..color = petal.withValues(alpha: 0.92));
        canvas.drawCircle(Offset(ex, ey), 1.3, Paint()..color = gold);
      }

      blossom(w * 0.015, w * 0.062, h * 0.64);
      blossom(w * 0.985, w * 0.938, h * 0.64);

      // 缝隙 1（0.20）：琥珀蜜滴
      final dx = w * 0.20;
      canvas.drawPath(
        Path()
          ..moveTo(dx, h * 0.71)
          ..cubicTo(dx + 3.2, h * 0.81, dx + 3.2, h * 0.90, dx, h * 0.90)
          ..cubicTo(dx - 3.2, h * 0.90, dx - 3.2, h * 0.81, dx, h * 0.71)
          ..close(),
        Paint()..color = gold.withValues(alpha: 0.72 + pulse * 0.20),
      );

      // 缝隙 3（0.60）：两片松绿小叶
      canvas.save();
      canvas.translate(w * 0.595, h * 0.86);
      canvas.rotate(-0.42);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 9, height: 4),
        Paint()..color = leaf.withValues(alpha: 0.72),
      );
      canvas.restore();

      // 缝隙 4（0.80）：极简小蜜蜂剪影
      final beeC = Offset(w * 0.80, h * 0.80 + math.sin(t * math.pi * 4) * 1.4);
      canvas.drawOval(
        Rect.fromCenter(center: beeC, width: 7.5, height: 4.8),
        Paint()..color = gold.withValues(alpha: 0.90),
      );
      canvas.drawOval(
        Rect.fromCenter(
            center: beeC + const Offset(-1, -3.2), width: 4.8, height: 2.6),
        Paint()..color = petal.withValues(alpha: 0.78),
      );
      return;
    }

    // community_starlit_hive：青黛山脊 + 缝隙松尖 + 右侧缝隙发光六角小亭 + 微星
    final ridge = isDark ? const Color(0xFF2C4D63) : const Color(0xFF6F97A6);
    final pine = isDark ? const Color(0xFF48768C) : const Color(0xFF2D4B5E);
    const light = Color(0xFFF5BE4F);

    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.88)
        ..quadraticBezierTo(w * 0.20, h * 0.72, w * 0.40, h * 0.84)
        ..quadraticBezierTo(w * 0.68, h * 0.92, w * 0.84, h * 0.76)
        ..quadraticBezierTo(w * 0.93, h * 0.72, w, h * 0.82)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = ridge.withValues(alpha: isDark ? 0.44 : 0.22),
    );

    // 缝隙松尖
    for (final (fx, topY) in const [(0.20, 0.70), (0.40, 0.75), (0.60, 0.72)]) {
      final px = w * fx;
      canvas.drawPath(
        Path()
          ..moveTo(px - 3.2, h * 0.94)
          ..lineTo(px, h * topY)
          ..lineTo(px + 3.2, h * 0.94)
          ..close(),
        Paint()..color = pine.withValues(alpha: 0.72),
      );
    }

    // 缝隙 4（0.80）：发光六角小亭
    final hx = w * 0.80;
    canvas.drawCircle(
      Offset(hx, h * 0.82),
      9,
      Paint()
        ..color =
            light.withValues(alpha: (isDark ? 0.22 : 0.14) + pulse * 0.08),
    );
    canvas.drawPath(
      Path()
        ..moveTo(hx - 7.5, h * 0.73)
        ..lineTo(hx, h * 0.60)
        ..lineTo(hx + 7.5, h * 0.73)
        ..close(),
      Paint()..color = pine.withValues(alpha: 0.92),
    );
    canvas.drawRect(
      Rect.fromLTWH(hx - 5, h * 0.73, 10, h * 0.19),
      Paint()..color = pine.withValues(alpha: 0.84),
    );
    canvas.drawRect(
      Rect.fromLTWH(hx - 2.3, h * 0.77, 4.6, h * 0.11),
      Paint()..color = light.withValues(alpha: 0.96),
    );

    // 端头微星
    for (final (fx, fy, phase) in const [
      (0.05, 0.30, 0.0),
      (0.41, 0.24, 0.35),
      (0.95, 0.32, 0.70),
    ]) {
      final starOp =
          0.30 + 0.60 * (0.5 + 0.5 * math.sin((t * 2 + phase) * math.pi * 2));
      canvas.drawCircle(
        Offset(w * fx, h * fy),
        1.3,
        Paint()..color = light.withValues(alpha: starOp),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CommunityTabPainter old) =>
      old.specId != specId || old.isDark != isDark;
}
