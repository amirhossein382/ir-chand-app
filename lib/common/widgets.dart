import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_application/common/chart.dart';
import 'package:flutter_application/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomCard extends StatelessWidget {
  const CustomCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      elevation: 4.3,
      margin: .zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class CustomCircularAvatar extends StatelessWidget {
  const CustomCircularAvatar({super.key, this.width = 40});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.deepPurple,
      ),
    );
  }
}

class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    super.key,
    required this.themeData,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
    required this.assetPrice,
    required this.assetChangePercent,
    this.withChart = false,
  });

  final ThemeData themeData;
  final bool withChart;
  final String assetSymbol;
  final String assetName;
  final String assetFlag;
  final String assetPrice;
  final String assetChangePercent;

  @override
  Widget build(BuildContext context) {
    return Ink(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: themeData.shadowColor.withValues(alpha: .45),
            blurRadius: 6,
            offset: const Offset(0, 4.5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisAlignment: .spaceBetween,
        children: [
          Row(
            spacing: 8,
            children: [
              const CustomCircularAvatar(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assetName,
                    style: themeData.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(assetSymbol),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  const Icon(
                    CupertinoIcons.arrow_up,
                    color: Colors.green,
                    size: 16,
                  ),
                  Text(
                    assetChangePercent,
                    style: themeData.textTheme.titleMedium?.apply(
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              Text(
                assetPrice,
                style: themeData.textTheme.displaySmall?.apply(
                  fontSizeFactor: .82,
                ),
              ),
            ],
          ),

          if (withChart) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Chart(
                chartHeight: 85,
                chartPonits: [
                  ChartDataPoint(value: 16),
                  ChartDataPoint(value: 6),
                  ChartDataPoint(value: 8.5),
                  ChartDataPoint(value: 18),
                  ChartDataPoint(value: 2),
                  ChartDataPoint(value: 3.8),
                  ChartDataPoint(value: 8),
                  ChartDataPoint(value: 9.35),
                  ChartDataPoint(value: 9),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CurveRectTween extends RectTween {
  CurveRectTween({super.begin, super.end, required this.curve});
  final Curve curve;

  @override
  Rect lerp(double t) {
    return super.lerp(curve.transform(t))!;
  }
}

class ChartSkeleton extends StatelessWidget {
  final double height;
  const ChartSkeleton({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.read<ThemeCubit>().state == ThemeMode.light
            ? const Color(0xFFE5E5E5)
            : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class CustomTabBar extends StatelessWidget {
  const CustomTabBar({super.key, required this.tabs});
  final List<Widget> tabs;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TabBar(
      splashBorderRadius: BorderRadius.circular(24),
      overlayColor: WidgetStatePropertyAll(
        colorScheme.onSurface.withValues(alpha: 0.08),
      ),
      splashFactory: InkSplash.splashFactory,
      labelPadding: EdgeInsets.zero,
      indicatorPadding: EdgeInsets.zero,
      dividerHeight: 0,
      tabAlignment: TabAlignment.fill,

      indicator: BoxDecoration(
        color: colorScheme.onSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      labelColor: colorScheme.surface,
      indicatorSize: TabBarIndicatorSize.tab,
      tabs: tabs,
    );
  }
}

class ElevatedTextField extends StatelessWidget {
  const ElevatedTextField({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .25),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search Your Currency",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
