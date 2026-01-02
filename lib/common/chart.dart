import 'dart:ui';

import 'package:flutter/material.dart';

class ChartDataPoint {
  final double value;

  ChartDataPoint({required this.value});
}

class Chart extends StatefulWidget {
  const Chart({super.key, required this.chartHeight});

  final double chartHeight;

  @override
  State<Chart> createState() => _ChartState();
}

class _ChartState extends State<Chart> with TickerProviderStateMixin {
  late final AnimationController animationController;
  late final Animation animation;
  late final AnimationController pulseAnimationController;
  int? touchedIndex;
  double? touchedX;
  double? animatedTouchX;

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
      reverseDuration: const Duration(milliseconds: 450),
    );

    animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    );
    animationController.forward();
    pulseAnimationController = AnimationController(vsync: this)
      ..stop()
      ..reset()
      ..repeat(period: const Duration(milliseconds: 1500));
  }

  @override
  void dispose() {
    animationController.dispose();
    pulseAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final List<ChartDataPoint> chartData = [
      ChartDataPoint(value: 16),
      ChartDataPoint(value: 6),
      ChartDataPoint(value: 8.5),
      ChartDataPoint(value: 18),
      ChartDataPoint(value: 2),
      ChartDataPoint(value: 3.8),
      ChartDataPoint(value: 8),
      ChartDataPoint(value: 9.35),
      ChartDataPoint(value: 9),
    ];
    return SizedBox(
      height: widget.chartHeight,
      width: double.infinity,
      child: GestureDetector(
        onTapDown: (details) =>
            _handleTouch(details.localPosition, immediate: true),
        onPanDown: (details) =>
            _handleTouch(details.localPosition, immediate: true),
        onPanUpdate: (details) => _handleTouch(details.localPosition),
        onPanEnd: (details) => setState(() {
          touchedIndex = null;
        }),
        child: CustomPaint(
          painter: ChartPainter(
            themeData,
            widget.chartHeight,
            chartData,
            animation: animation,
            touchedIndex: touchedIndex,
            touchedX: touchedX,
            pulseAnimation: pulseAnimationController,
          ),
        ),
      ),
    );
  }

  void _handleTouch(Offset localPos, {bool immediate = false}) {
    final width = context.size!.width;
    final segmentWidth = width / (9 - 1);
    final targetIndex = (localPos.dx / segmentWidth).round().clamp(0, 8);
    final targetX = targetIndex * segmentWidth;

    setState(() {
      touchedIndex = targetIndex;

      if (immediate || animatedTouchX == null) {
        animatedTouchX = targetX;
      } else {
        animatedTouchX = lerpDouble(animatedTouchX!, targetX, 0.25);
      }

      touchedX = animatedTouchX;
    });
  }
}

class ChartPainter extends CustomPainter {
  final ThemeData themeData;
  final double chartHeight;
  final List<ChartDataPoint> chartData;
  final Animation animation;
  final Animation pulseAnimation;
  final int? touchedIndex;
  final double? touchedX;

  ChartPainter(
    this.themeData,
    this.chartHeight,
    this.chartData, {
    required this.animation,
    this.touchedIndex,
    this.touchedX,
    required this.pulseAnimation,
  }) : super(repaint: Listenable.merge([animation, pulseAnimation]));

  @override
  void paint(Canvas canvas, Size size) {
    final path = drawPath(false, canvas, size);
    final metrics = path.computeMetrics().first;
    final animatedPath = metrics.extractPath(
      0,
      metrics.length * animation.value,
    );
    final animatedFillPath = Path.from(animatedPath)
      ..lineTo(size.width * animation.value, chartHeight)
      ..lineTo(0, chartHeight)
      ..close();

    final paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(animatedPath, paint);
    paint.style = PaintingStyle.fill;
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.green.withValues(alpha: .752),
        themeData.colorScheme.surface.withValues(alpha: .1),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(animatedFillPath, paint);
    if (touchedIndex != null) {
      final maxValue = chartData
          .map((e) => e.value)
          .reduce((a, b) => a > b ? a : b);

      final segmentWidth = size.width / (chartData.length - 1);
      final double x = touchedX!;
      final double exactIndex = x / segmentWidth;
      final int leftIndex = exactIndex.floor().clamp(0, chartData.length - 1);
      final int rightIndex = exactIndex.ceil().clamp(0, chartData.length - 1);
      final double leftValue = chartData[leftIndex].value;
      final double rightValue = chartData[rightIndex].value;
      final double t = exactIndex - leftIndex;
      final double interpolatedValue = lerpDouble(leftValue, rightValue, t)!;
      final double y =
          chartHeight - (interpolatedValue / maxValue * chartHeight);

      drawPulseCircle(
        canvas,
        Offset(x, y),
        pulseAnimation.value,
        color: Colors.green,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: chartData[touchedIndex!].value.toString(),
          style: themeData.textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final tooltipWidth = textPainter.width + 16;
      final tooltipHeight = textPainter.height + 8;

      final dx = (touchedX! - tooltipWidth / 2).clamp(
        0,
        size.width - tooltipWidth,
      );
      final dy = (y - tooltipHeight - 24).clamp(
        0.0,
        chartHeight - tooltipHeight,
      );

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(dx.toDouble(), dy, tooltipWidth, tooltipHeight),
        const Radius.circular(8),
      );

      canvas.drawRRect(rect, Paint()..color = Colors.black87);

      textPainter.paint(canvas, Offset(dx + 8, dy + 4));
    }
  }

  void drawPulseCircle(
    Canvas canvas,
    Offset center,
    double animationValue, {
    required Color color,
  }) {
    const int waveCount = 2;
    const double maxRadius = 18;

    for (int i = 0; i < waveCount; i++) {
      final double progress = (animationValue + i / waveCount) % 1.0;

      final eased = Curves.easeOut.transform(progress);
      final radius = lerpDouble(0, maxRadius, eased)!;
      final opacity = (1.0 - eased).clamp(0.0, 1.0);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color.withValues(alpha: opacity * 0.6);

      canvas.drawCircle(center, radius, paint);
    }

    final innerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;

    canvas.drawCircle(center, 4.5, innerPaint);
  }

  Path drawPath(bool closePath, Canvas canvas, Size size) {
    final width = size.width;
    final height = chartHeight;

    double maxValue = chartData
        .map((data) => data.value)
        .reduce((a, b) => a > b ? a : b);

    final segmentWidth = width / (chartData.length - 1);
    final path = Path();

    path.moveTo(0, height - (chartData[0].value / maxValue * height));
    path.lineTo(8, height - (chartData[0].value / maxValue * height));

    for (var i = 1; i < chartData.length; i++) {
      final x = i * segmentWidth;
      final y = height - (chartData[i].value / maxValue * height);

      final prevX = (i - 1) * segmentWidth;
      final prevY = height - (chartData[i - 1].value / maxValue * height);

      final controlX1 = (prevX + x) / 2;
      final controlY1 = prevY;
      final controlX2 = (prevX + x) / 2;
      final controlY2 = y;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
    }

    if (closePath) {
      path.lineTo(width, height);
      path.lineTo(0, height);
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
