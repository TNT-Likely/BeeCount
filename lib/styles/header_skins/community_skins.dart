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

/// 三款典藏皮肤的丰富微动效画笔（单 Controller，整数倍频无缝循环，无 blur）。
class _CommunityAmbientPainter extends CustomPainter {
  _CommunityAmbientPainter({
    required this.specId,
    required this.isDark,
    required this.anim,
  }) : super(repaint: anim);

  final String specId;
  final bool isDark;
  final Animation<double> anim;

  void _drawStar4(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.16, c.dy - r * 0.16, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.16, c.dy + r * 0.16, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.16, c.dy + r * 0.16, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.16, c.dy - r * 0.16, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawMiniBee(
    Canvas canvas,
    Offset pos,
    double angle,
    double wingPhase,
    double scale,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    final flap = math.sin(wingPhase) * 0.55;
    // 半透明振翅
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(-0.8 * scale, -2.6 * scale);
      canvas.rotate(side * (0.45 + flap * 0.55));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * 1.4 * scale, -2.2 * scale),
          width: 4.8 * scale,
          height: 2.7 * scale,
        ),
        Paint()..color = Colors.white.withValues(alpha: isDark ? 0.72 : 0.85),
      );
      canvas.restore();
    }
    // 金色小身躯 + 墨纹
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 7.4 * scale,
        height: 4.6 * scale,
      ),
      Paint()..color = const Color(0xFFF5B72F),
    );
    final stripe = Paint()
      ..color = const Color(0xFF3E260C).withValues(alpha: 0.82)
      ..strokeWidth = 1.15 * scale;
    canvas.drawLine(
      Offset(-1.1 * scale, -2.0 * scale),
      Offset(-1.1 * scale, 2.0 * scale),
      stripe,
    );
    canvas.drawLine(
      Offset(1.1 * scale, -2.0 * scale),
      Offset(1.1 * scale, 2.0 * scale),
      stripe,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = anim.value;
    final w = size.width;
    final h = size.height;

    if (specId == 'community_woodblock_lamp') {
      // 1. 摇曳呼吸的暖金台灯光锥 + 核心焦光
      final breath = 0.5 + 0.5 * math.sin(t * math.pi * 2);
      final flicker = 0.5 + 0.5 * math.sin(t * math.pi * 2 * 3 + 0.6);
      final conePath = Path()
        ..moveTo(w * 0.68, h * 0.28)
        ..lineTo(w * 0.82, h * 0.28)
        ..lineTo(w * 0.96, h * 0.88)
        ..lineTo(w * 0.42, h * 0.88)
        ..close();
      canvas.drawPath(
        conePath,
        Paint()
          ..shader = LinearGradient(
            begin: const Alignment(0.45, -0.45),
            end: const Alignment(0.15, 0.85),
            colors: [
              const Color(0xFFFFDF8A).withValues(
                alpha: (isDark ? 0.24 : 0.14) + breath * 0.08 + flicker * 0.03,
              ),
              const Color(0xFFFFC152).withValues(
                alpha: (isDark ? 0.10 : 0.06) + breath * 0.04,
              ),
              const Color(0xFFFFBA4A).withValues(alpha: 0),
            ],
            stops: const [0.0, 0.52, 1.0],
          ).createShader(Offset.zero & size),
      );

      final glowCenter = Offset(w * 0.74, h * 0.36);
      final glowR = math.max(w, h) * 0.36;
      canvas.drawCircle(
        glowCenter,
        glowR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFDC82)
                  .withValues(alpha: (isDark ? 0.28 : 0.18) + breath * 0.10),
              const Color(0xFFFFBA4A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: glowCenter, radius: glowR)),
      );

      // 2. 两缕缓缓升腾摇曳的松烟/木屑细烟丝
      for (var i = 0; i < 2; i++) {
        final baseX = w * (0.50 + i * 0.09);
        final sway1 = math.sin((t + i * 0.4) * math.pi * 2) * 10;
        final sway2 = math.cos((t * 2 + i * 0.5) * math.pi * 2) * 8;
        final wisp = Path()
          ..moveTo(baseX, h * 0.80)
          ..cubicTo(
            baseX + sway1,
            h * 0.65,
            baseX - sway2,
            h * 0.50,
            baseX + sway1 * 0.7,
            h * 0.34,
          );
        canvas.drawPath(
          wisp,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFFFFEAC0).withValues(alpha: 0),
                const Color(0xFFFFEAC0)
                    .withValues(alpha: isDark ? 0.16 : 0.20),
                const Color(0xFFFFEAC0).withValues(alpha: 0),
              ],
            ).createShader(Rect.fromLTWH(baseX - 24, h * 0.32, 48, h * 0.50))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0 - i * 0.4
            ..strokeCap = StrokeCap.round,
        );
      }

      // 3. 14 粒在灯锥内缓缓浮升的温暖金尘（含柔和光晕与轻柔摆动）
      const motes = [
        (0.54, 0.80, 2.2, 0.00, 1),
        (0.62, 0.74, 1.8, 0.11, 2),
        (0.68, 0.82, 2.4, 0.20, 1),
        (0.73, 0.68, 1.6, 0.29, 2),
        (0.79, 0.76, 2.1, 0.38, 1),
        (0.58, 0.66, 1.5, 0.46, 2),
        (0.65, 0.78, 2.5, 0.54, 1),
        (0.76, 0.62, 1.7, 0.62, 2),
        (0.83, 0.72, 1.9, 0.70, 1),
        (0.60, 0.84, 1.6, 0.78, 1),
        (0.70, 0.58, 2.0, 0.85, 2),
        (0.86, 0.66, 1.5, 0.91, 1),
        (0.50, 0.72, 1.4, 0.33, 1),
        (0.74, 0.86, 1.8, 0.66, 2),
      ];
      for (final (fx, fy, r, phase, speed) in motes) {
        final p = (t * speed + phase) % 1.0;
        final op = (p < 0.18 ? p / 0.18 : (p > 0.82 ? (1 - p) / 0.18 : 1.0))
            .clamp(0.0, 1.0);
        final sway = math.sin((t * 2 + phase) * math.pi * 2) * 7.5;
        final pos = Offset(w * fx + sway - p * 6, h * fy - p * h * 0.28);
        canvas.drawCircle(
          pos,
          r * 2.6,
          Paint()
            ..shader = RadialGradient(
              colors: [
                const Color(0xFFFFE599)
                    .withValues(alpha: op * (isDark ? 0.36 : 0.24)),
                const Color(0xFFFFE599).withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: pos, radius: r * 2.6)),
        );
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color = const Color(0xFFFFF1C1)
                .withValues(alpha: op * (isDark ? 0.88 : 0.70)),
        );
      }

      // 4. 铜灯沿与刻刀刃的四角微闪光斑
      for (final (fx, fy, phase) in const [
        (0.77, 0.24, 0.12),
        (0.66, 0.73, 0.48),
        (0.84, 0.60, 0.78),
      ]) {
        final twinkle =
            math.pow(0.5 + 0.5 * math.sin((t * 2 + phase) * math.pi * 2), 3)
                .toDouble();
        if (twinkle > 0.15) {
          _drawStar4(
            canvas,
            Offset(w * fx, h * fy),
            3.2 + twinkle * 4.2,
            const Color(0xFFFFF4CC)
                .withValues(alpha: twinkle * (isDark ? 0.90 : 0.72)),
          );
        }
      }
      return;
    }

    if (specId == 'community_honey_jar') {
      // 1. 斜照暖阳呼吸光束
      final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);
      final shaftShift = math.sin(t * math.pi * 2) * 10;
      final sunBeam = Path()
        ..moveTo(w * 0.08 + shaftShift, 0)
        ..lineTo(w * 0.46 + shaftShift, 0)
        ..lineTo(w * 0.92 + shaftShift * 0.6, h * 0.92)
        ..lineTo(w * 0.48 + shaftShift * 0.6, h * 0.92)
        ..close();
      canvas.drawPath(
        sunBeam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFFE59D)
                  .withValues(alpha: (isDark ? 0.14 : 0.22) + pulse * 0.08),
              const Color(0xFFFFCE67)
                  .withValues(alpha: (isDark ? 0.08 : 0.10) + pulse * 0.04),
              const Color(0xFFFFCE67).withValues(alpha: 0),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Offset.zero & size),
      );

      // 2. 琥珀蜜罐内部柔光呼吸
      final jarCenter = Offset(w * 0.72, h * 0.60);
      final jarR = math.max(w, h) * 0.26;
      canvas.drawCircle(
        jarCenter,
        jarR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFC547)
                  .withValues(alpha: (isDark ? 0.30 : 0.18) + pulse * 0.12),
              const Color(0xFFF0941A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: jarCenter, radius: jarR)),
      );

      // 3. 蜂蜜棒末端缓慢拉丝滴落的动态琥珀蜜滴 + 落杯涟漪（每周期 2 滴）
      final dp = (t * 2) % 1.0;
      final dropX = w * 0.605;
      final startY = h * 0.46;
      final landY = h * 0.66;
      if (dp < 0.72) {
        final fallP = (dp / 0.72).clamp(0.0, 1.0);
        // 前 40% 缓慢拉长聚集，后 60% 加速落入杯中
        final dropY = fallP < 0.42
            ? startY + (fallP / 0.42) * 10
            : startY + 10 + math.pow((fallP - 0.42) / 0.58, 2.0) * (landY - startY - 10);
        final dropR = fallP < 0.42 ? 2.2 + (fallP / 0.42) * 2.0 : 3.8;
        final stretch = fallP < 0.42 ? 1.5 : 1.9;
        final dropPath = Path()
          ..moveTo(dropX, dropY - dropR * stretch)
          ..cubicTo(
            dropX + dropR,
            dropY - dropR * 0.2,
            dropX + dropR,
            dropY + dropR,
            dropX,
            dropY + dropR,
          )
          ..cubicTo(
            dropX - dropR,
            dropY + dropR,
            dropX - dropR,
            dropY - dropR * 0.2,
            dropX,
            dropY - dropR * stretch,
          )
          ..close();
        canvas.drawPath(
          dropPath,
          Paint()..color = const Color(0xFFF0A21B).withValues(alpha: 0.92),
        );
        canvas.drawCircle(
          Offset(dropX - dropR * 0.3, dropY + dropR * 0.1),
          dropR * 0.32,
          Paint()..color = const Color(0xFFFFF4C8).withValues(alpha: 0.85),
        );
      } else {
        // 蜜滴落入后的金色扩散微涟漪
        final ripP = ((dp - 0.72) / 0.28).clamp(0.0, 1.0);
        final ripAlpha = (1 - ripP) * 0.75;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(dropX, landY),
            width: 8 + ripP * 26,
            height: 3.5 + ripP * 10,
          ),
          Paint()
            ..color = const Color(0xFFFFD56B).withValues(alpha: ripAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }

      // 4. 12 粒斜阳花粉 + 轻旋白花瓣
      const particles = [
        (0.24, 0.26, 2.0, 0.00, false),
        (0.38, 0.44, 1.7, 0.12, false),
        (0.52, 0.34, 2.4, 0.24, true),
        (0.64, 0.48, 1.8, 0.35, false),
        (0.45, 0.58, 2.2, 0.46, true),
        (0.76, 0.40, 1.9, 0.56, false),
        (0.32, 0.62, 2.1, 0.64, false),
        (0.58, 0.24, 2.6, 0.72, true),
        (0.84, 0.54, 1.6, 0.80, false),
        (0.18, 0.48, 1.8, 0.88, false),
        (0.68, 0.68, 2.0, 0.18, false),
        (0.42, 0.20, 2.5, 0.52, true),
      ];
      for (final (fx, fy, r, phase, isPetal) in particles) {
        final p = (t + phase) % 1.0;
        final op = (p < 0.16 ? p / 0.16 : (p > 0.84 ? (1 - p) / 0.16 : 1.0))
            .clamp(0.0, 1.0);
        final pos = Offset(
          w * fx + p * 34 + math.sin((t * 2 + phase) * math.pi * 2) * 5,
          h * fy + (isPetal ? p * 26 : -p * 18),
        );
        if (isPetal) {
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate((t * 2 + phase) * math.pi * 2);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: r * 2.4, height: r * 1.3),
            Paint()
              ..color = const Color(0xFFFFFBF0)
                  .withValues(alpha: op * (isDark ? 0.68 : 0.86)),
          );
          canvas.restore();
        } else {
          canvas.drawCircle(
            pos,
            r * 2.2,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  const Color(0xFFFFE599)
                      .withValues(alpha: op * (isDark ? 0.42 : 0.30)),
                  const Color(0xFFFFE599).withValues(alpha: 0),
                ],
              ).createShader(Rect.fromCircle(center: pos, radius: r * 2.2)),
          );
          canvas.drawCircle(
            pos,
            r,
            Paint()
              ..color = const Color(0xFFFFF6D6)
                  .withValues(alpha: op * (isDark ? 0.86 : 0.74)),
          );
        }
      }

      // 5. 两只绕蜜罐与花枝翩跹飞舞的迷你金蜂（整数倍频 8 字轨迹 + 高速振翅）
      final a1 = t * math.pi * 2;
      final bee1 = Offset(
        w * 0.52 + math.cos(a1) * w * 0.11,
        h * 0.36 + math.sin(a1 * 2) * h * 0.055,
      );
      final vx1 = -math.sin(a1) * w * 0.11;
      final vy1 = 2 * math.cos(a1 * 2) * h * 0.055;
      _drawMiniBee(canvas, bee1, math.atan2(vy1, vx1) * 0.35, t * math.pi * 2 * 24, 1.05);

      final a2 = (t + 0.5) * math.pi * 2;
      final bee2 = Offset(
        w * 0.80 + math.cos(a2) * w * 0.07,
        h * 0.48 + math.sin(a2) * h * 0.05,
      );
      _drawMiniBee(canvas, bee2, math.sin(a2) * 0.25, t * math.pi * 2 * 28 + 1.2, 0.82);
      return;
    }

    // community_starlit_hive：流动双层极光绸带 + 闪烁星群 + 2 颗错峰流星 + 6 只灯阁萤火 + 阁楼暖光呼吸
    final wave = 0.5 + 0.5 * math.sin(t * math.pi * 2);

    // 1. 双层起伏流动极光绸带（青碧 + 微金）
    for (var layer = 0; layer < 2; layer++) {
      final phase = layer * 0.45;
      final dy1 = math.sin((t + phase) * math.pi * 2) * 14;
      final dy2 = math.cos((t + phase) * math.pi * 2) * 12;
      final ribbon = Path()
        ..moveTo(-w * 0.05, h * (0.16 + layer * 0.07) + dy1)
        ..cubicTo(
          w * 0.24,
          h * (0.04 + layer * 0.06) - dy2,
          w * 0.48,
          h * (0.28 + layer * 0.05) + dy1,
          w * 0.78,
          h * (0.10 + layer * 0.04) - dy1 * 0.6,
        );
      canvas.drawPath(
        ribbon,
        Paint()
          ..shader = LinearGradient(
            colors: layer == 0
                ? [
                    const Color(0xFF5EEAD4).withValues(alpha: 0),
                    const Color(0xFF6CE6D8).withValues(
                      alpha: (isDark ? 0.24 : 0.16) + wave * 0.08,
                    ),
                    const Color(0xFF99F6E4).withValues(
                      alpha: (isDark ? 0.18 : 0.12) + wave * 0.05,
                    ),
                    const Color(0xFF5EEAD4).withValues(alpha: 0),
                  ]
                : [
                    const Color(0xFFFBD97C).withValues(alpha: 0),
                    const Color(0xFFFBD97C).withValues(
                      alpha: (isDark ? 0.18 : 0.12) + (1 - wave) * 0.07,
                    ),
                    const Color(0xFF7CE4D6).withValues(
                      alpha: (isDark ? 0.14 : 0.09),
                    ),
                    const Color(0xFFFBD97C).withValues(alpha: 0),
                  ],
          ).createShader(Rect.fromLTWH(0, 0, w * 0.85, h * 0.42))
          ..style = PaintingStyle.stroke
          ..strokeWidth = layer == 0 ? 28 : 18
          ..strokeCap = StrokeCap.round,
      );
    }

    // 2. 阁楼暖窗呼吸柔光
    final lanternCenter = Offset(w * 0.79, h * 0.56);
    final lanternR = math.max(w, h) * 0.22;
    canvas.drawCircle(
      lanternCenter,
      lanternR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFD670)
                .withValues(alpha: (isDark ? 0.28 : 0.14) + wave * 0.10),
            const Color(0xFFFFB84A).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: lanternCenter, radius: lanternR)),
    );

    // 3. 14 颗错峰闪烁的星点与四角星芒
    const stars = [
      (0.10, 0.14, 1.5, 0.00, true),
      (0.22, 0.22, 1.2, 0.15, false),
      (0.31, 0.10, 2.0, 0.28, true),
      (0.42, 0.19, 1.4, 0.42, false),
      (0.53, 0.12, 1.8, 0.55, true),
      (0.62, 0.24, 1.3, 0.68, false),
      (0.16, 0.31, 1.3, 0.78, false),
      (0.37, 0.29, 1.6, 0.86, true),
      (0.49, 0.32, 1.2, 0.34, false),
      (0.68, 0.16, 1.5, 0.92, false),
      (0.08, 0.26, 1.2, 0.48, false),
      (0.26, 0.16, 1.4, 0.62, false),
      (0.58, 0.08, 1.3, 0.20, false),
      (0.45, 0.09, 1.7, 0.74, true),
    ];
    for (final (fx, fy, r, phase, cross) in stars) {
      final tw = 0.25 + 0.75 * (0.5 + 0.5 * math.sin((t * 2 + phase) * math.pi * 2));
      final pos = Offset(w * fx, h * fy);
      if (cross) {
        _drawStar4(
          canvas,
          pos,
          r * (1.8 + tw * 1.4),
          const Color(0xFFFFF7D6).withValues(alpha: tw * (isDark ? 0.92 : 0.74)),
        );
      } else {
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color = const Color(0xFFFFF8DC)
                .withValues(alpha: tw * (isDark ? 0.85 : 0.68)),
        );
      }
    }

    // 4. 6 只绕灯阁翩跹飞舞的暖金萤火虫
    const fireflies = [
      (0.68, 0.56, 0.00, 1.0),
      (0.84, 0.50, 0.18, 0.9),
      (0.63, 0.66, 0.36, 1.1),
      (0.75, 0.46, 0.54, 0.85),
      (0.89, 0.62, 0.72, 0.95),
      (0.56, 0.58, 0.88, 0.80),
    ];
    for (final (fx, fy, phase, sc) in fireflies) {
      final angle = (t * 2 + phase) * math.pi * 2;
      final glow = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(angle * 1.5));
      final pos = Offset(
        w * fx + math.cos(angle) * 11 * sc,
        h * fy + math.sin(angle * 0.5) * 9 * sc,
      );
      canvas.drawCircle(
        pos,
        8.5 * sc,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFE08A).withValues(alpha: glow * 0.62),
              const Color(0xFFFFE08A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: pos, radius: 8.5 * sc)),
      );
      canvas.drawCircle(
        pos,
        1.9 * sc,
        Paint()..color = const Color(0xFFFFF6D0).withValues(alpha: glow),
      );
    }

    // 5. 两颗错峰划过星空的流星
    void drawMeteor(double startT, double spanT, double sx, double sy, double dx, double dy) {
      if (t < startT || t > startT + spanT) return;
      final p = (t - startT) / spanT;
      final alpha = math.sin(math.pi * p) * (isDark ? 0.92 : 0.72);
      final head = Offset(w * sx + p * dx, h * sy + p * dy);
      final tail = head - Offset(dx * 0.38, dy * 0.38);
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
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        head,
        2.1,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha),
      );
    }

    drawMeteor(0.06, 0.22, 0.10, 0.12, 92, 38);
    drawMeteor(0.56, 0.20, 0.36, 0.08, 78, 32);
  }

  @override
  bool shouldRepaint(covariant _CommunityAmbientPainter old) =>
      old.specId != specId || old.isDark != isDark;
}

/// 56dp 悬浮底栏微缩动态插画装饰层（景物落于 5 项按钮缝隙与左右端头，不压图标文字）。
class _CommunityTabDeco extends StatelessWidget {
  const _CommunityTabDeco({required this.specId, required this.isDark});

  final String specId;
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimTabShell(
        seconds: 8,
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

  void _drawMiniStar4(Canvas canvas, Offset c, double r, Color color) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.26, c.dy - r * 0.26)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + r * 0.26, c.dy + r * 0.26)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.26, c.dy + r * 0.26)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - r * 0.26, c.dy - r * 0.26)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);

    if (specId == 'community_woodblock_lamp') {
      final line = isDark ? const Color(0xFF7FD2CE) : const Color(0xFF2D6664);
      final warm = isDark ? const Color(0xFFF9CC62) : const Color(0xFFD98B1E);
      final wood = isDark ? const Color(0xFF6B4E38) : const Color(0xFF9C7656);

      // 实色木案底缘 + 木纹细线
      canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.87)
          ..quadraticBezierTo(w * 0.5, h * 0.83, w, h * 0.87)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = wood.withValues(alpha: isDark ? 0.42 : 0.24),
      );
      canvas.drawLine(
        Offset(w * 0.10, h * 0.93),
        Offset(w * 0.88, h * 0.93),
        Paint()
          ..color = warm.withValues(alpha: isDark ? 0.16 : 0.18)
          ..strokeWidth = 0.8,
      );

      // 左端迷你青瓷铜灯 + 呼吸暖光锥 + 上升微尘
      final beam = Path()
        ..moveTo(w * 0.044, h * 0.50)
        ..lineTo(w * 0.074, h * 0.50)
        ..lineTo(w * 0.108, h * 0.92)
        ..lineTo(w * 0.012, h * 0.92)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              warm.withValues(alpha: (isDark ? 0.34 : 0.24) + pulse * 0.10),
              warm.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, h * 0.48, w * 0.12, h * 0.46)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.032, h)
          ..lineTo(w * 0.032, h * 0.58)
          ..quadraticBezierTo(w * 0.032, h * 0.42, w * 0.058, h * 0.42),
        Paint()
          ..color = warm.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.042, h * 0.51)
          ..quadraticBezierTo(w * 0.058, h * 0.36, w * 0.076, h * 0.51)
          ..close(),
        Paint()..color = line.withValues(alpha: 0.95),
      );
      // 迷你灯锥里升腾的两粒小金尘
      for (var i = 0; i < 2; i++) {
        final mp = (t * 2 + i * 0.5) % 1.0;
        final op = math.sin(math.pi * mp);
        canvas.drawCircle(
          Offset(w * (0.048 + i * 0.018), h * (0.86 - mp * 0.30)),
          1.2,
          Paint()..color = const Color(0xFFFFF0B8).withValues(alpha: op * 0.9),
        );
      }

      // 缝隙 1（0.20）：卷曲刨花 + 轻飘木屑点
      final curl = Paint()
        ..color = warm.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.20, h * 0.85), width: 7.5, height: 6.5),
        0.35,
        math.pi * 1.5,
        false,
        curl,
      );
      final chipP = (t + 0.2) % 1.0;
      canvas.drawCircle(
        Offset(w * 0.20 + math.sin(t * math.pi * 2) * 3, h * (0.76 - chipP * 0.35)),
        1.1,
        Paint()..color = warm.withValues(alpha: math.sin(math.pi * chipP) * 0.72),
      );

      // 缝隙 2（0.40）：木柄刻刀 + 刀锋闪光
      canvas.drawLine(
        Offset(w * 0.388, h * 0.90),
        Offset(w * 0.412, h * 0.72),
        Paint()
          ..color = wood.withValues(alpha: 0.88)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(w * 0.412, h * 0.72),
        Offset(w * 0.422, h * 0.63),
        Paint()
          ..color = line.withValues(alpha: 0.92)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
      final glint = math.pow(0.5 + 0.5 * math.sin(t * math.pi * 2 * 2), 3).toDouble();
      if (glint > 0.2) {
        _drawMiniStar4(
          canvas,
          Offset(w * 0.422, h * 0.61),
          2.6 + glint * 2.2,
          const Color(0xFFFFF4CC).withValues(alpha: glint * 0.9),
        );
      }

      // 缝隙 3（0.60）：朱红小木刻印章
      final chopRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.60, h * 0.83), width: 7.5, height: 7.5),
        const Radius.circular(1.6),
      );
      canvas.drawRRect(
        chopRect,
        Paint()..color = const Color(0xFFC44D42).withValues(alpha: isDark ? 0.32 : 0.20),
      );
      canvas.drawRRect(
        chopRect,
        Paint()
          ..color = const Color(0xFFC44D42).withValues(alpha: 0.82)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

      // 缝隙 4（0.80）：袅袅摇曳小香烟丝
      final sWob = math.sin(t * math.pi * 2) * 3.2;
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.80, h * 0.88)
          ..cubicTo(
            w * 0.80 + sWob,
            h * 0.68,
            w * 0.80 - sWob,
            h * 0.48,
            w * 0.80 + sWob * 0.6,
            h * 0.26,
          ),
        Paint()
          ..color = line.withValues(alpha: (isDark ? 0.36 : 0.28) + pulse * 0.14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round,
      );

      // 右端靛墨碟 + 动态墨纹涟漪
      final dishC = Offset(w * 0.945, h * 0.87);
      canvas.drawOval(
        Rect.fromCenter(center: dishC, width: 18, height: 7),
        Paint()..color = line.withValues(alpha: 0.78),
      );
      canvas.drawOval(
        Rect.fromCenter(center: dishC.translate(0, -0.5), width: 12, height: 4),
        Paint()
          ..color = (isDark ? const Color(0xFF3A588C) : const Color(0xFF213C54))
              .withValues(alpha: 0.92),
      );
      final inkRip = (t * 2) % 1.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: dishC.translate(0, -0.5),
          width: 4 + inkRip * 10,
          height: 1.5 + inkRip * 3.0,
        ),
        Paint()
          ..color = const Color(0xFF93C5FD).withValues(alpha: (1 - inkRip) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      );
      return;
    }

    if (specId == 'community_honey_jar') {
      final leaf = isDark ? const Color(0xFF83B88F) : const Color(0xFF426A4C);
      final gold = isDark ? const Color(0xFFFAD05A) : const Color(0xFFD68414);
      final petal = isDark ? const Color(0xFFFFF5E0) : Colors.white;

      // 底部暖蜜木底缘 + 流光高光
      canvas.drawPath(
        Path()
          ..moveTo(0, h * 0.88)
          ..quadraticBezierTo(w * 0.5, h * 0.82, w, h * 0.88)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = gold.withValues(alpha: isDark ? 0.28 : 0.20),
      );

      // 左右两端随风轻摆的小白花枝
      final sway = math.sin(t * math.pi * 2) * 2.6;
      void blossom(double sx, double ex, double ey, double dir) {
        final tx = ex + sway * dir;
        final ty = ey + math.cos(t * math.pi * 2) * 1.1;
        canvas.drawPath(
          Path()
            ..moveTo(sx, h * 0.95)
            ..quadraticBezierTo((sx + tx) / 2, h * 0.72, tx, ty),
          Paint()
            ..color = leaf.withValues(alpha: 0.86)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        // 5 瓣小白花
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 2 / 5 + t * 0.3;
          canvas.drawCircle(
            Offset(tx + math.cos(a) * 2.4, ty + math.sin(a) * 2.4),
            1.7,
            Paint()..color = petal.withValues(alpha: 0.94),
          );
        }
        canvas.drawCircle(Offset(tx, ty), 1.5, Paint()..color = gold);
      }

      blossom(w * 0.014, w * 0.062, h * 0.56, 1);
      blossom(w * 0.986, w * 0.938, h * 0.56, -1);

      // 缝隙 1（0.20）：缓慢下拉滴落的动态琥珀蜜滴 + 涟漪
      final dx = w * 0.20;
      final dp = (t * 2) % 1.0;
      if (dp < 0.75) {
        final fp = dp / 0.75;
        final y = h * (0.28 + fp * fp * 0.58);
        canvas.drawPath(
          Path()
            ..moveTo(dx, y - 5.2)
            ..cubicTo(dx + 3.2, y, dx + 3.2, y + 3.6, dx, y + 3.6)
            ..cubicTo(dx - 3.2, y + 3.6, dx - 3.2, y, dx, y - 5.2)
            ..close(),
          Paint()..color = gold.withValues(alpha: 0.92),
        );
      } else {
        final rp = (dp - 0.75) / 0.25;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(dx, h * 0.88),
            width: 5 + rp * 12,
            height: 2 + rp * 3,
          ),
          Paint()
            ..color = gold.withValues(alpha: (1 - rp) * 0.82)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }

      // 缝隙 2（0.40）：随风轻飘的小白花瓣
      final pp = (t + 0.35) % 1.0;
      final px = w * 0.38 + pp * 16 + math.sin(t * math.pi * 2 * 2) * 3;
      final py = h * (0.20 + pp * 0.66);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(t * math.pi * 2 * 2);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 5.2, height: 2.8),
        Paint()..color = petal.withValues(alpha: math.sin(math.pi * pp) * 0.88),
      );
      canvas.restore();

      // 缝隙 3（0.60）：两片松绿嫩叶 + 闪光琥珀蜜珠
      canvas.save();
      canvas.translate(w * 0.595, h * 0.85);
      canvas.rotate(-0.42 + math.sin(t * math.pi * 2) * 0.08);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 9.5, height: 4.2),
        Paint()..color = leaf.withValues(alpha: 0.82),
      );
      canvas.restore();
      canvas.drawCircle(
        Offset(w * 0.608, h * 0.76),
        2.3,
        Paint()..color = gold.withValues(alpha: 0.75 + pulse * 0.22),
      );

      // 缝隙 4（0.80）：高速振翅悬停飞舞的迷你小蜜蜂 + 虚线飞行轨
      final bx = w * 0.80 + math.sin(t * math.pi * 2 * 2) * 5.0;
      final by = h * 0.62 + math.cos(t * math.pi * 2 * 3) * 4.5;
      for (var d = 1; d <= 3; d++) {
        final dt = (t - d * 0.025 + 1.0) % 1.0;
        final tx = w * 0.80 + math.sin(dt * math.pi * 2 * 2) * 5.0;
        final ty = h * 0.62 + math.cos(dt * math.pi * 2 * 3) * 4.5;
        canvas.drawCircle(
          Offset(tx, ty),
          1.1 - d * 0.15,
          Paint()..color = gold.withValues(alpha: 0.45 - d * 0.10),
        );
      }
      final wingLift = math.sin(t * math.pi * 2 * 18) * 1.4;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bx - 1.2, by - 3.3 + wingLift * 0.4),
          width: 5.0,
          height: 2.6,
        ),
        Paint()..color = petal.withValues(alpha: 0.88),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bx + 1.4, by - 3.1 - wingLift * 0.4),
          width: 4.4,
          height: 2.4,
        ),
        Paint()..color = petal.withValues(alpha: 0.72),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(bx, by), width: 7.8, height: 4.8),
        Paint()..color = gold.withValues(alpha: 0.96),
      );
      canvas.drawLine(
        Offset(bx, by - 2.1),
        Offset(bx, by + 2.1),
        Paint()
          ..color = const Color(0xFF42280B).withValues(alpha: 0.82)
          ..strokeWidth = 1.2,
      );
      return;
    }

    // community_starlit_hive：顶部柔波极光丝带 + 青黛山脊 + 微摆松尖 + 发光小亭 + 萤火与迷你流星
    final ridge = isDark ? const Color(0xFF2B5269) : const Color(0xFF6B94A4);
    final pine = isDark ? const Color(0xFF4E829A) : const Color(0xFF2B4A5E);
    const light = Color(0xFFF6C453);

    // 1. 顶部流动极光丝带（避开按钮主体，紧贴顶沿柔光）
    final aWob = math.sin(t * math.pi * 2) * 3.0;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.04, h * 0.16 + aWob)
        ..quadraticBezierTo(w * 0.28, h * 0.05 - aWob, w * 0.52, h * 0.18 + aWob)
        ..quadraticBezierTo(w * 0.74, h * 0.28 - aWob, w * 0.94, h * 0.12 + aWob),
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF5EEAD4).withValues(alpha: 0),
            const Color(0xFF6CE6D8).withValues(alpha: isDark ? 0.32 : 0.22),
            const Color(0xFFFAD77C).withValues(alpha: isDark ? 0.24 : 0.16),
            const Color(0xFF5EEAD4).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.34))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // 2. 青黛远山脊
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.88)
        ..quadraticBezierTo(w * 0.20, h * 0.71, w * 0.40, h * 0.84)
        ..quadraticBezierTo(w * 0.68, h * 0.92, w * 0.84, h * 0.75)
        ..quadraticBezierTo(w * 0.93, h * 0.71, w, h * 0.82)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = ridge.withValues(alpha: isDark ? 0.52 : 0.26),
    );

    // 3. 缝隙松尖 + 随风轻摆 + 升腾小萤火
    for (final (idx, fx, topY) in const [
      (0, 0.20, 0.68),
      (1, 0.40, 0.73),
      (2, 0.60, 0.70),
    ]) {
      final px = w * fx;
      final tipSway = math.sin((t + idx * 0.3) * math.pi * 2) * 1.4;
      canvas.drawPath(
        Path()
          ..moveTo(px - 3.6, h * 0.95)
          ..lineTo(px + tipSway, h * topY)
          ..lineTo(px + 3.6, h * 0.95)
          ..close(),
        Paint()..color = pine.withValues(alpha: 0.82),
      );
      final fp = (t * 2 + idx * 0.33) % 1.0;
      final fOp = math.sin(math.pi * fp);
      final fy = h * (0.76 - fp * 0.46);
      final fxPos = px + math.sin((t * 2 + idx) * math.pi * 2) * 4.0;
      canvas.drawCircle(
        Offset(fxPos, fy),
        3.2,
        Paint()..color = light.withValues(alpha: fOp * 0.35),
      );
      canvas.drawCircle(
        Offset(fxPos, fy),
        1.2,
        Paint()..color = const Color(0xFFFFF5CC).withValues(alpha: fOp * 0.92),
      );
    }

    // 4. 缝隙 4（0.80）：发光六角小亭 + 呼吸光晕
    final hx = w * 0.80;
    canvas.drawCircle(
      Offset(hx, h * 0.80),
      11.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            light.withValues(alpha: (isDark ? 0.36 : 0.22) + pulse * 0.14),
            light.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(hx, h * 0.80), radius: 11.5)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(hx - 8.0, h * 0.72)
        ..lineTo(hx, h * 0.58)
        ..lineTo(hx + 8.0, h * 0.72)
        ..close(),
      Paint()..color = pine.withValues(alpha: 0.95),
    );
    canvas.drawRect(
      Rect.fromLTWH(hx - 5.2, h * 0.72, 10.4, h * 0.21),
      Paint()..color = pine.withValues(alpha: 0.88),
    );
    canvas.drawRect(
      Rect.fromLTWH(hx - 2.4, h * 0.76, 4.8, h * 0.12),
      Paint()..color = light.withValues(alpha: 0.86 + pulse * 0.14),
    );

    // 5. 端头与缝隙闪烁四角星芒
    for (final (fx, fy, phase) in const [
      (0.045, 0.28, 0.0),
      (0.40, 0.22, 0.35),
      (0.60, 0.24, 0.60),
      (0.955, 0.30, 0.82),
    ]) {
      final starOp =
          0.32 + 0.68 * (0.5 + 0.5 * math.sin((t * 2 + phase) * math.pi * 2));
      _drawMiniStar4(
        canvas,
        Offset(w * fx, h * fy),
        2.2 + starOp * 1.4,
        const Color(0xFFFFF5CC).withValues(alpha: starOp),
      );
    }

    // 6. 顶沿迷你流星（每周期划过一次）
    if (t < 0.26) {
      final mp = t / 0.26;
      final mAlpha = math.sin(math.pi * mp) * (isDark ? 0.88 : 0.70);
      final head = Offset(w * 0.10 + mp * 44, h * 0.16 + mp * 12);
      final tail = head - const Offset(18, 5);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFF7D6).withValues(alpha: 0),
              const Color(0xFFFFF7D6).withValues(alpha: mAlpha),
            ],
          ).createShader(Rect.fromPoints(tail, head))
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CommunityTabPainter old) =>
      old.specId != specId || old.isDark != isDark;
}
