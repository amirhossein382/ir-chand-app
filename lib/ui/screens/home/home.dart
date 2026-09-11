import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application/common/chart.dart';
import 'package:flutter_application/common/utils.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/ui/screens/home/bloc/home_bloc.dart';
import 'package:flutter_application/ui/screens/home/bloc/markets_bloc.dart';
import 'package:flutter_application/ui/screens/home/home_assets_grid_view.dart';
import 'package:flutter_application/ui/screens/home/home_float_action.dart';
import 'package:flutter_application/ui/screens/home/home_header.dart';
import 'package:flutter_application/ui/network.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
      body: MultiBlocListener(
        listeners: [
          BlocListener<HomeBloc, HomeState>(
            listener: (context, state) async {
              if (state is HomeErrorState) {
                return showDialog<void>(
                  context: context,
                  builder: ((context) {
                    return AlertDialog(
                      title: const Text('Connection Error'),
                      content: const Text('Check your internet connection.'),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Ok'),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    );
                  }),
                );
              }
            },
          ),
          BlocListener<MarketsBloc, MarketsState>(
            listener: (context, state) async {
              if (state is MarketsCategoryChangedErrorState ||
                  state is MarketsLoadMoreErrorState) {
                paginationNotifier.value = null;
                return showDialog<void>(
                  context: context,
                  builder: ((context) {
                    return AlertDialog(
                      title: const Text('Connection Error'),
                      content: const Text('This is a demo alert dialog.'),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Ok'),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    );
                  }),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<NetworkCubit, NetworkState>(
          builder: (context, state) {
            final showOffline =
                state.status == NetworkStatus.disconnected ||
                state.status == NetworkStatus.serverUnavailable;

            if (state.status == NetworkStatus.connected) {
              context.read<HomeBloc>().add(const HomeStartedEvent());
            }
            return Stack(
              children: [
                AnimatedPadding(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.only(top: showOffline ? 76 : 0),
                  child: FetchMoreIndicator(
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
                      padding: EdgeInsets.fromLTRB(
                        24,
                        topPadding,
                        24,
                        bottomPadding,
                      ),
                      children: [
                        HomeHeader(
                          themeData: themeData,
                          currentTime: currentTime,
                        ),
                        const SizedBox(height: 32),

                        Column(
                          spacing: 32,
                          children: [
                            BlocBuilder<HomeBloc, HomeState>(
                              buildWhen: (previous, current) {
                                return current is HomeInitialState ||
                                    current is HomeSuccessState ||
                                    current is HomeDollarWebSocketUpdateState ||
                                    current is HomeEmptyState;
                              },
                              builder: (context, state) {
                                if (state is HomeInitialState) {
                                  return CurrencyCard.loading(
                                    themeData: themeData,
                                    withChart: true,
                                  );
                                }
                                if (state is HomeSuccessState ||
                                    state is HomeDollarWebSocketUpdateState) {
                                  late MarketDollarResponseModel dollar;
                                  if (state is HomeSuccessState) {
                                    dollar = state.dollar;
                                  } else if (state
                                      is HomeDollarWebSocketUpdateState) {
                                    dollar = state.dollar;
                                  }
                                  final high = dollar.chart.high;
                                  final low = dollar.chart.low;
                                  final points = dollar.chart.points
                                      .map(
                                        (point) =>
                                            ChartDataPoint(value: point.price),
                                      )
                                      .toList();
                                  return CurrencyCard.datawWithChart(
                                    themeData: themeData,
                                    assetSymbol: dollar.marketModel.symbol,
                                    assetName: dollar.marketModel.name,
                                    assetFlag: dollar.marketModel.iconPath,
                                    assetPrice: dollar.marketModel.price
                                        .toString(),
                                    assetChangePercent: dollar
                                        .marketModel
                                        .changePercent
                                        .toString(),
                                    high: high.toString(),
                                    low: low.toString(),
                                    points: points,
                                  );
                                }
                                if (state is HomeEmptyState){
                                  return const SizedBox();
                                }
                                debugPrint(
                                  "Unknown bloc state ${state.toString()}.",
                                );
                                return Text(
                                  "Unknown bloc state ${state.toString()}.",
                                );
                              },
                            ),
                            BlocBuilder<HomeBloc, HomeState>(
                              buildWhen: (previous, current) {
                                return current is HomeInitialState ||
                                    current is HomeSuccessState ||
                                    current is HomeEmptyState;
                              },
                              builder: (context, state) {
                                if (state is HomeInitialState) {
                                  return HomeAssetsGridView.loading(
                                    themeData: themeData,
                                    paginationNotifier: paginationNotifier,
                                  );
                                }
                                if (state is HomeSuccessState) {
                                  final markets = state.markets;
                                  return HomeAssetsGridView.withData(
                                    themeData: themeData,
                                    paginationNotifier: paginationNotifier,
                                    initialItems: markets.items,
                                    hasNext: markets.hasNext,
                                    nextCursor: markets.nextCursor,
                                  );
                                }
                                if (state is HomeEmptyState) {
                                  return Column(
                                    crossAxisAlignment: .center,
                                    mainAxisAlignment: .center,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 70,
                                          bottom: 8,
                                        ),
                                        child: Image.asset(
                                          width: 300,
                                          "assets/images/empty_state_1.png",
                                        ),
                                      ),
                                      Text(
                                        "No Data Yet",
                                        style: themeData.textTheme.displaySmall,
                                      ),
                                      Text(
                                        "Currency, crypto and gold prices will apppear here\nonce the market data is available.",
                                        style: themeData.textTheme.bodyMedium,
                                        textAlign: .center,
                                      ),
                                    ],
                                  );
                                }
                                debugPrint(
                                  "Unknown bloc state ${state.toString()}.",
                                );
                                return Text(
                                  "Unknown bloc state ${state.toString()}.",
                                );
                                // HomeAssetsGridView
                              },
                            ),
                          ],
                        ),
                        // BlocBuilder<HomeBloc, HomeState>(
                        //   buildWhen: (previous, current) =>
                        //       current is! HomeErrorState,
                        //   builder: (context, state) {
                        //     if (state is HomeInitialState) {
                        //       return Skeletonizer(
                        //         child: Column(
                        //           children: [
                        //             CurrencyCard.loading(
                        //               themeData: themeData,
                        //               withChart: true,
                        //             ),
                        //             const SizedBox(height: 32),
                        //             HomeAssetsGridView.loading(
                        //               themeData: themeData,
                        //               paginationNotifier: paginationNotifier,
                        //             ),
                        //           ],
                        //         ),
                        //       );
                        //     }
                        //     if (state is HomeSuccessState) {
                        //       final dollar = state.dollar;
                        //       final high = dollar.chart.high;
                        //       final low = dollar.chart.low;
                        //       final points = dollar.chart.points
                        //           .map(
                        //             (point) =>
                        //                 ChartDataPoint(value: point.price),
                        //           )
                        //           .toList();
                        //       final markets = state.markets;
                        //       return Column(
                        //         children: [
                        //           CurrencyCard.datawWithChart(
                        //             themeData: themeData,
                        //             assetSymbol: dollar.marketModel.symbol,
                        //             assetName: dollar.marketModel.name,
                        //             assetFlag: dollar.marketModel.iconPath,
                        //             assetPrice: dollar.marketModel.price
                        //                 .toString(),
                        //             assetChangePercent: dollar
                        //                 .marketModel
                        //                 .changePercent
                        //                 .toString(),
                        //             high: high.toString(),
                        //             low: low.toString(),
                        //             points: points,
                        //           ),
                        //           const SizedBox(height: 32),
                        //           HomeAssetsGridView.withData(
                        //             hasNext: markets.hasNext,
                        //             nextCursor: markets.nextCursor,
                        //             initialItems: markets.items,
                        //             themeData: themeData,
                        //             paginationNotifier: paginationNotifier,
                        //           ),
                        //         ],
                        //       );
                        //     }
                        // if (state is HomeEmptyState) {
                        //   return Column(
                        //     crossAxisAlignment: .center,
                        //     mainAxisAlignment: .center,
                        //     children: [
                        //       Padding(
                        //         padding: const EdgeInsets.only(
                        //           top: 70,
                        //           bottom: 8,
                        //         ),
                        //         child: Image.asset(
                        //           width: 300,
                        //           "assets/images/empty_state_1.png",
                        //         ),
                        //       ),
                        //       Text(
                        //         "No Data Yet",
                        //         style: themeData.textTheme.displaySmall,
                        //       ),
                        //       Text(
                        //         "Currency, crypto and gold prices will apppear here\nonce the market data is available.",
                        //         style: themeData.textTheme.bodyMedium,
                        //         textAlign: .center,
                        //       ),
                        //     ],
                        //   );
                        // }
                        //     debugPrint(state.toString());
                        //     return const Text("unknown");
                        //   },
                        // ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  // offset: Offset(1,showOffline ? 0 : - 8),
                  top: showOffline ? 0 : -100,
                  left: 24,
                  right: 24,
                  child: SafeArea(
                    bottom: false,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: themeData.colorScheme.error,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        spacing: 4,
                        children: [
                          const Text(
                            'No internet connection',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          LoadingAnimationWidget.staggeredDotsWave(
                            color: Colors.white,
                            size: 25,
                          ),
                        ],
                      ),
                    ),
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
            );
          },
        ),
      ),
    );
  }
}
