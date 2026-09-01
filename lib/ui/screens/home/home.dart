import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application/common/chart.dart';
import 'package:flutter_application/common/utils.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/screens/home/bloc/home_bloc.dart';
import 'package:flutter_application/ui/screens/home/bloc/markets_bloc.dart';
import 'package:flutter_application/ui/screens/home/home_assets_grid_view.dart';
import 'package:flutter_application/ui/screens/home/home_float_action.dart';
import 'package:flutter_application/ui/screens/home/home_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ValueNotifier<MarketsPagination?> paginationNotifier;

  @override
  void initState() {
    paginationNotifier = ValueNotifier(null);
    super.initState();
  }

  @override
  void dispose() {
    paginationNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final currentTime = DateTime.now();
    final phonePadding = MediaQuery.paddingOf(context);
    final topPadding = phonePadding.top;
    final bottomPadding = phonePadding.bottom;

    return Scaffold(
      floatingActionButton: const HomeFloatAction(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          FetchMoreIndicator(
            onAction: () async {
              final completer = Completer<void>();
              if (paginationNotifier.value != null &&
                  paginationNotifier.value!.nextCursor != null) {
                context.read<MarketsBloc>().add(
                  MarketsLoadMoreEvent(
                    nextCursor: paginationNotifier.value!.nextCursor!,
                    completer: completer,
                  ),
                );
                return completer.future;
              }
            },
            themeData: themeData,
            paginationNotifier: paginationNotifier,
            child: ListView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(24, topPadding, 24, bottomPadding),
              children: [
                HomeHeader(themeData: themeData, currentTime: currentTime),
                const SizedBox(height: 32),
                BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    if (state is HomeInitialState) {
                      return CurrencyCard.loading(
                        themeData: themeData,
                        withChart: true,
                      );
                    }
                    if (state is HomeSuccessState) {
                      final dollar = state.dollar;
                      final high = dollar.chart.high;
                      final low = dollar.chart.low;
                      final points = dollar.chart.points
                          .map((point) => ChartDataPoint(value: point.price))
                          .toList();
                      return CurrencyCard.datawWithChart(
                        themeData: themeData,
                        assetSymbol: dollar.marketModel.symbol,
                        assetName: dollar.marketModel.name,
                        assetFlag: dollar.marketModel.iconPath,
                        assetPrice: dollar.marketModel.price.toString(),
                        assetChangePercent: dollar.marketModel.changePercent
                            .toString(),
                        high: high.toString(),
                        low: low.toString(),
                        points: points,
                      );
                    }
                    if (state is HomeErrorState) {
                      debugPrint(state.error);
                      return Text(state.error);
                    }
                    debugPrint(state.toString());
                    return const Text("unknown");
                  },
                ),
                const SizedBox(height: 32),
                HomeAssetsGridView(
                  themeData: themeData,
                  paginationNotifier: paginationNotifier,
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topPadding + 20,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentGeometry.topCenter,
                    end: AlignmentGeometry.bottomCenter,
                    colors: [
                      themeData.colorScheme.surface, // Colors.white,
                      themeData.colorScheme.surface.withValues(
                        alpha: .7,
                      ), // Colors.white.withValues(alpha: .9),
                      themeData.colorScheme.surface.withValues(
                        alpha: .0,
                      ), // Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: bottomPadding + 20,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentGeometry.bottomCenter,
                    end: AlignmentGeometry.topCenter,
                    colors: [
                      themeData.colorScheme.surface, // Colors.white,
                      themeData.colorScheme.surface.withValues(
                        alpha: .7,
                      ), // Colors.white.withValues(alpha: .9),
                      themeData.colorScheme.surface.withValues(
                        alpha: .0,
                      ), // Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
