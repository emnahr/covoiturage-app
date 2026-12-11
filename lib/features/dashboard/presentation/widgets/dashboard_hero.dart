import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';

class DashboardHero extends StatelessWidget {
  const DashboardHero({
    super.key,
    required this.onFindRide,
    required this.onPublishRide,
  });

  final VoidCallback onFindRide;
  final VoidCallback onPublishRide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 720;
        final copy = _HeroCopy(
          onFindRide: onFindRide,
          onPublishRide: onPublishRide,
          compact: compact,
        );
        final illustration = const _RouteIllustration();

        return Container(
          padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
          decoration: BoxDecoration(
            color: AppColors.sun,
            borderRadius: BorderRadius.circular(AppRadii.modal),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    copy,
                    const SizedBox(height: AppSpacing.lg),
                    illustration,
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(flex: 5, child: illustration),
                  ],
                ),
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.onFindRide,
    required this.onPublishRide,
    required this.compact,
  });

  final VoidCallback onFindRide;
  final VoidCallback onPublishRide;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            'TABLEAU DE BORD',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.inkForeground, letterSpacing: 1.1),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Yalla, on partage\nla route.',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontSize: compact ? 38 : 52,
            height: 0.98,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Trouve une place avec des personnes qui vont dans ta direction. '
          'Partage les frais et profite du trajet.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: AppColors.ink.withValues(alpha: 0.78)),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (compact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: 'Trouver un trajet',
                expand: true,
                onPressed: onFindRide,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Publier un trajet',
                variant: AppButtonVariant.outlined,
                expand: true,
                onPressed: onPublishRide,
              ),
            ],
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Trouver un trajet',
                icon: Icons.arrow_forward_rounded,
                iconAtEnd: true,
                onPressed: onFindRide,
              ),
              AppButton(
                label: 'Publier un trajet',
                icon: Icons.add_circle_outline_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: onPublishRide,
              ),
            ],
          ),
      ],
    );
  }
}

class _RouteIllustration extends StatelessWidget {
  const _RouteIllustration();

  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: 1.32,
      child: CustomPaint(painter: _RouteIllustrationPainter()),
    );
  }
}

class _RouteIllustrationPainter extends CustomPainter {
  const _RouteIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 440, size.height / 330);

    final sea = Paint()..color = AppColors.mint;
    final seaPath = Path()
      ..moveTo(320, 0)
      ..cubicTo(268, 70, 352, 112, 330, 172)
      ..cubicTo(314, 222, 404, 252, 396, 330)
      ..lineTo(440, 330)
      ..lineTo(440, 0)
      ..close();
    canvas.drawPath(seaPath, sea);

    final sunPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(const Offset(58, 252), 40, sunPaint);

    final route = Path()
      ..moveTo(96, 52)
      ..cubicTo(190, 62, 140, 128, 222, 144)
      ..cubicTo(292, 158, 246, 220, 300, 236)
      ..cubicTo(338, 248, 322, 284, 350, 296);
    canvas.drawPath(
      route,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round,
    );
    _drawDashedRoute(canvas, route);
    _drawStop(canvas, const Offset(96, 52), 'Tunis');
    _drawStop(canvas, const Offset(222, 144), 'Sousse');
    _drawStop(canvas, const Offset(300, 236), 'Mahdia');
    _drawStop(canvas, const Offset(350, 296), 'Sfax');
    canvas.restore();
  }

  void _drawDashedRoute(Canvas canvas, Path route) {
    final paint = Paint()
      ..color = AppColors.sun
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in route.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 10).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 24;
      }
    }
  }

  void _drawStop(Canvas canvas, Offset point, String label) {
    canvas.drawCircle(
      point,
      10,
      Paint()
        ..color = AppColors.card
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      point,
      10,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(point, 3.5, Paint()..color = AppColors.primary);

    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final labelOffset = switch (label) {
      'Tunis' => point + const Offset(-14, -32),
      'Sousse' => point + const Offset(-78, 8),
      'Mahdia' => point + const Offset(-78, 8),
      _ => point + const Offset(-60, -26),
    };
    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(labelOffset.dx, labelOffset.dy, text.width + 18, 24),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      labelRect,
      Paint()
        ..color = AppColors.card
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      labelRect,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    text.paint(canvas, labelOffset + const Offset(9, 4));
  }

  @override
  bool shouldRepaint(covariant _RouteIllustrationPainter oldDelegate) => false;
}
