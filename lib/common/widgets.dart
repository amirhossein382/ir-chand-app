import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter_application/common/chart.dart';
import 'package:flutter_application/common/utils.dart';
import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
  const CurrencyCard.loading({
    super.key,
    required this.themeData,
    this.withChart = false,
    this.isLoading = true,
  }) : assetSymbol = "USD",
       assetName = "US DOLLAR",
       assetFlag = "NULL",
       assetPrice = "150000",
       assetChangePercent = "3.5",
       high = "H:132,000",
       low = "H:129,000",
       points = const [];

  const CurrencyCard.data({
    super.key,
    required this.themeData,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
    required this.assetPrice,
    required this.assetChangePercent,
  }) : isLoading = false,
       withChart = false,
       high = "H:132,000",
       low = "H:129,000",
       points = const [];

  const CurrencyCard.datawWithChart({
    super.key,
    required this.themeData,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
    required this.assetPrice,
    required this.assetChangePercent,
    required this.high,
    required this.low,
    required this.points,
  }) : isLoading = false,
       withChart = true;

  final ThemeData themeData;
  final bool withChart;
  final String assetSymbol;
  final String assetName;
  final String assetFlag;
  final String assetPrice;
  final String assetChangePercent;
  final String high;
  final String low;
  final List<ChartDataPoint> points;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return _buildData(context);
  }

  Widget _buildData(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading,
      enableSwitchAnimation: true,
      child: Ink(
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
              crossAxisAlignment: .start,
              spacing: 8,
              children: [
                const Skeleton.leaf(child: CustomCircularAvatar()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assetName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: themeData.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        assetSymbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (withChart)
                  Column(
                    children: [
                      Text(
                        "H:$high",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "L:$low",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                    Icon(
                      double.parse(assetChangePercent) < 0
                          ? CupertinoIcons.arrow_down
                          : CupertinoIcons.arrow_up,
                      color: double.parse(assetChangePercent) < 0
                          ? Colors.red
                          : Colors.green,
                      size: 16,
                    ),
                    Text(
                      assetChangePercent,
                      style: themeData.textTheme.titleMedium?.apply(
                        color: double.parse(assetChangePercent) < 0
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
                Text(
                  NumberFormat('#,###').format(int.parse(assetPrice)),
                  overflow: TextOverflow.ellipsis,
                  style: themeData.textTheme.displaySmall?.apply(
                    fontSizeFactor: .82,
                  ),
                ),
              ],
            ),
            if (withChart) ...[
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Skeleton.replace(
                  replacement: ChartSkeleton(
                    height: 85,
                    themeMode: context.read<ThemeCubit>().state,
                  ),
                  child: Chart(
                    chartHeight: 85,
                    chartPonits: points,
                    isNegative: double.parse(assetChangePercent) < 0,
                  ),
                ),
              ),
            ],
          ],
        ),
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
  final ThemeMode themeMode;
  const ChartSkeleton({
    super.key,
    required this.height,
    required this.themeMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: themeMode == ThemeMode.light
            ? const Color(0xFFE5E5E5)
            : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class CustomTabBar extends StatelessWidget {
  const CustomTabBar({super.key, required this.tabs, required this.onTap});
  final List<Widget> tabs;
  final Function(int index) onTap;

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
      onTap: onTap,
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

class FetchMoreIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onAction;
  final ThemeData themeData;
  final ValueNotifier<MarketsPagination?> paginationNotifier;

  const FetchMoreIndicator({
    super.key,
    required this.child,
    required this.onAction,
    required this.themeData,
    required this.paginationNotifier,
  });

  @override
  Widget build(BuildContext context) {
    const height = 150;
    return CustomRefreshIndicator(
      onRefresh: onAction,
      trigger: IndicatorTrigger.trailingEdge,
      trailingScrollIndicatorVisible: false,
      leadingScrollIndicatorVisible: true,
      durations: const RefreshIndicatorDurations(
        completeDuration: Duration(seconds: 1),
      ),
      child: child,
      builder:
          (BuildContext context, Widget child, IndicatorController controller) {
            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final dy =
                    controller.value.clamp(0.0, 1.25) *
                    -(height - (height * 0.25));
                return Stack(
                  children: [
                    child,
                    if (paginationNotifier.value != null &&
                        paginationNotifier.value!.nextCursor != null)
                      PositionedIndicatorContainer(
                        controller: controller,
                        displacement: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 16,
                          ),
                          transform: Matrix4.translationValues(0.0, dy, 0.0),
                          decoration: BoxDecoration(
                            color: themeData.colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: switch (controller.state) {
                            IndicatorState.idle => null,
                            IndicatorState.dragging ||
                            IndicatorState.canceling => const Column(
                              spacing: 8,
                              children: [
                                Icon(Icons.keyboard_arrow_up),
                                Text("Pull to fetch more"),
                              ],
                            ),
                            IndicatorState.armed ||
                            IndicatorState.settling => const Column(
                              spacing: 8,
                              children: [
                                Icon(Icons.check),
                                Text("Release to fetch more"),
                              ],
                            ),
                            IndicatorState.loading => const Column(
                              spacing: 8,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                Text("Fetching..."),
                              ],
                            ),
                            IndicatorState.complete ||
                            IndicatorState.finalizing => const IntrinsicWidth(
                              child: Row(
                                spacing: 8,
                                children: [
                                  Text("Fetched"),
                                  Icon(CupertinoIcons.check_mark),
                                ],
                              ),
                            ),
                          },
                        ),
                      ),
                  ],
                );
              },
            );
          },
    );
  }
}
