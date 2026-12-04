import 'dart:ui';

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

class ChartDataPoint {
  final int value;

  const ChartDataPoint({required this.value});
}

class Chart extends StatefulWidget {
  const Chart({
    super.key,
    required this.chartHeight,
    required this.chartPonits,
    required this.isNegative,
  });
  final bool isNegative;
  final List<ChartDataPoint> chartPonits;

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
            widget.chartPonits,
            animation: animation,
            touchedIndex: touchedIndex,
            touchedX: touchedX,
            pulseAnimation: pulseAnimationController,
            isNegative: widget.isNegative,
          ),
        ),
      ),
    );
  }

  void _handleTouch(Offset localPos, {bool immediate = false}) {
    final width = context.size!.width;

    final pointCount = widget.chartPonits.length;

    if (pointCount < 2) return;

    final segmentWidth = width / (pointCount - 1);

    final targetIndex = (localPos.dx / segmentWidth).round().clamp(
      0,
      pointCount - 1,
    );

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
  final bool isNegative;

  ChartPainter(
    this.themeData,
    this.chartHeight,
    this.chartData, {
    required this.animation,
    this.touchedIndex,
    this.touchedX,
    required this.pulseAnimation,
    required this.isNegative,
  }) : super(repaint: Listenable.merge([animation, pulseAnimation]));

  @override
  void paint(Canvas canvas, Size size) {
    if (chartData.isEmpty) return;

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
      ..color = isNegative ? Colors.red : Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(animatedPath, paint);

    paint.style = PaintingStyle.fill;

    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isNegative
            ? Colors.red.withValues(alpha: .752)
            : Colors.green.withValues(alpha: .752),
        themeData.colorScheme.surface.withValues(alpha: .1),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(animatedFillPath, paint);

    // -----------------------------
    // Touch / Tooltip
    // -----------------------------

    if (touchedIndex != null && touchedX != null && chartData.length >= 2) {
      final values = chartData.map((e) => e.value);

      final dataMin = values.reduce((a, b) => a < b ? a : b);

      final dataMax = values.reduce((a, b) => a > b ? a : b);

      final range = dataMax - dataMin;

      final padding = range == 0 ? dataMax.abs() * 0.001 : range * 0.08;

      final minValue = dataMin - padding;
      final maxValue = dataMax + padding;

      final segmentWidth = size.width / (chartData.length - 1);

      final double x = touchedX!;

      final double exactIndex = x / segmentWidth;

      final int leftIndex = exactIndex.floor().clamp(0, chartData.length - 1);

      final int rightIndex = exactIndex.ceil().clamp(0, chartData.length - 1);

      final double leftValue = chartData[leftIndex].value.toDouble();

      final double rightValue = chartData[rightIndex].value.toDouble();

      final double t = exactIndex - leftIndex;

      final double interpolatedValue = lerpDouble(leftValue, rightValue, t)!;

      // مهم:
      // Y را با همان scale ای محاسبه می‌کنیم
      // که خود Chart با آن رسم شده.
      final double y = _getY(interpolatedValue, minValue, maxValue);

      drawPulseCircle(
        canvas,
        Offset(x, y),
        pulseAnimation.value,
        color: isNegative ? Colors.red : Colors.green,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: NumberFormat(
            '#,###',
          ).format(chartData[touchedIndex!].value.toInt()),
          style: themeData.textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final tooltipWidth = textPainter.width + 16;

      final tooltipHeight = textPainter.height + 8;

      final dx = (x - tooltipWidth / 2).clamp(0.0, size.width - tooltipWidth);

      final dy = (y - tooltipHeight - 24).clamp(
        0.0,
        chartHeight - tooltipHeight,
      );

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(dx, dy, tooltipWidth, tooltipHeight),
        const Radius.circular(8),
      );

      canvas.drawRRect(rect, Paint()..color = Colors.black87);

      textPainter.paint(canvas, Offset(dx + 8, dy + 4));
    }
  }

  // =========================================================
  // تبدیل مقدار Price به مختصات Y روی Canvas
  // =========================================================

  double _getY(double value, double minValue, double maxValue) {
    final range = maxValue - minValue;

    if (range == 0) {
      return chartHeight / 2;
    }

    final normalized = (value - minValue) / range;

    return chartHeight - (normalized * chartHeight);
  }

  // =========================================================
  // رسم خط Chart
  // =========================================================

  Path drawPath(bool closePath, Canvas canvas, Size size) {
    final width = size.width;
    final height = chartHeight;

    if (chartData.isEmpty) {
      return Path();
    }

    if (chartData.length == 1) {
      final path = Path();

      final y = height / 2;

      path.moveTo(0, y);
      path.lineTo(width, y);

      return path;
    }

    // -----------------------------
    // پیدا کردن min و max واقعی
    // -----------------------------

    final values = chartData.map((data) => data.value);

    final dataMin = values.reduce((a, b) => a < b ? a : b);

    final dataMax = values.reduce((a, b) => a > b ? a : b);

    // -----------------------------
    // اضافه کردن فضای خالی بالا و پایین
    // -----------------------------

    final range = dataMax - dataMin;

    final padding = range == 0 ? dataMax.abs() * 0.001 : range * 0.08;

    final minValue = dataMin - padding;
    final maxValue = dataMax + padding;

    // -----------------------------
    // فاصله بین نقاط
    // -----------------------------

    final segmentWidth = width / (chartData.length - 1);

    final path = Path();

    // نقطه اول
    final firstY = _getY(chartData.first.value.toDouble(), minValue, maxValue);

    path.moveTo(0, firstY);

    // -----------------------------
    // رسم نقاط بعدی
    // -----------------------------

    for (var i = 1; i < chartData.length; i++) {
      final x = i * segmentWidth;

      final y = _getY(chartData[i].value.toDouble(), minValue, maxValue);

      final prevX = (i - 1) * segmentWidth;

      final prevY = _getY(
        chartData[i - 1].value.toDouble(),
        minValue,
        maxValue,
      );

      final controlX1 = (prevX + x) / 2;

      final controlY1 = prevY;

      final controlX2 = (prevX + x) / 2;

      final controlY2 = y;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
    }

    if (closePath) {
      path.lineTo(width, height);

      path.lineTo(0, height);

      path.close();
    }

    return path;
  }

  // =========================================================
  // Pulse
  // =========================================================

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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
