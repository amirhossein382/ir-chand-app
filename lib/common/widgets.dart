import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_application/common/chart.dart';

class CustomCard extends StatelessWidget {
  const CustomCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      color: Colors.white,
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
    return CustomCard(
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
        color: Colors.grey.shade200,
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
    return TabBar(
      splashBorderRadius: BorderRadius.circular(24),
      overlayColor: WidgetStatePropertyAll(Colors.grey.shade300),
      splashFactory: InkSplash.splashFactory,
      labelPadding: EdgeInsets.zero,
      indicatorPadding: EdgeInsets.zero,
      dividerHeight: 0,
      tabAlignment: TabAlignment.fill,

      indicator: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      labelColor: Colors.white,
      indicatorSize: TabBarIndicatorSize.tab,
      tabs: tabs,
    );
  }
}
