import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_application/common/chart.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

class DetailDialog extends StatelessWidget {
  const DetailDialog({
    super.key,
    required this.themeData,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
    required this.assetPrice,
    required this.assetChangePercent,
  });

  final ThemeData themeData;
  final String assetSymbol;
  final String assetName;
  final String assetFlag;
  final String assetPrice;
  final String assetChangePercent;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Align(
      alignment: .center,
      child: Hero(
        tag: assetSymbol,
        createRectTween: (Rect? begin, Rect? end) {
          return CurveRectTween(
            begin: begin,
            end: end,
            curve: Curves.easeInOutQuad,
          );
        },
        flightShuttleBuilder:
            (
              BuildContext flightContext,
              Animation<double> animation,
              HeroFlightDirection flightDirection,
              BuildContext fromHeroContext,
              BuildContext toHeroContext,
            ) {
              return Material(
                color: themeData.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                child: FadeTransition(
                  opacity: animation.drive(
                    Tween<double>(begin: 0.785, end: 1.0),
                  ),
                  child: flightDirection == HeroFlightDirection.push
                      ? FittedBox(
                          child: Skeletonizer(
                            // enabled: true,
                            // effect: ShimmerEffect(
                            //   baseColor:
                            //       themeData.colorScheme.surfaceContainerHighest,
                            //   highlightColor:
                            //       themeData.colorScheme.surfaceContainer,
                            // ),
                            child: toHeroContext.widget,
                          ),
                        )
                      : ScaleTransition(
                          scale: animation.drive(
                            Tween<double>(begin: .9, end: 1),
                          ),
                          child: toHeroContext.widget,
                        ),
                ),
              );
            },
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size.width * 0.9),
            child: AssetDetail(
              assetPrice: assetPrice,
              themeData: themeData,
              assetChangePercent: assetChangePercent,
              assetSymbol: assetSymbol,
              assetName: assetName,
              assetFlag: assetFlag,
            ),
          ),
        ),
      ),
    );
  }
}

class AssetDetail extends StatelessWidget {
  const AssetDetail({
    super.key,
    required this.assetPrice,
    required this.themeData,
    required this.assetChangePercent,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
  });

  final ThemeData themeData;
  final String assetSymbol;
  final String assetName;
  final String assetFlag;
  final String assetPrice;
  final String assetChangePercent;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              spacing: 8,
              children: [
                const Skeleton.leaf(child: CustomCircularAvatar(width: 40)),
                Column(
                  crossAxisAlignment: .start,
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
                const Spacer(),
                const Column(children: [Text("H:132,000"), Text("L:129,000")]),
              ],
            ),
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

            const SizedBox(height: 48),
            Skeleton.replace(
              replacement: ChartSkeleton(
                height: 165,
                themeMode: context.read<ThemeCubit>().state,
              ),
              child: const Chart(
                chartHeight: 165,
                chartPonits: [
                  ChartDataPoint(value: 16),
                  ChartDataPoint(value: 6),
                  ChartDataPoint(value: 8),
                  ChartDataPoint(value: 18),
                  ChartDataPoint(value: 2),
                  ChartDataPoint(value: 3),
                  ChartDataPoint(value: 8),
                  ChartDataPoint(value: 9),
                  ChartDataPoint(value: 9),
                ],
                isNegative: false,
              ),
            ),
            const SizedBox(height: 24),
            DefaultTabController(
              length: 4,
              child: CustomTabBar(
                tabs: [
                  Tab(text: "1 DAY"),
                  Tab(text: "1 WEEK"),
                  Tab(text: "1 MONTH"),
                  Tab(text: "1 YEAR"),
                ],
                onTap: (int index) {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
