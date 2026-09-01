import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application/common/utils.dart';
import 'package:flutter_application/data/enums.dart';
import 'package:flutter_application/ui/screens/detail/detail_dialog.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/screens/home/bloc/markets_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeAssetsGridView extends StatelessWidget {
  const HomeAssetsGridView({
    super.key,
    required this.themeData,
    required this.paginationNotifier,
  });

  final ValueNotifier<MarketsPagination?> paginationNotifier;
  final ThemeData themeData;

  @override
  Widget build(BuildContext context) {
    final categories = MarketCategory.values;
    int itemCount = 4;
    List items = [];
    return Column(
      children: [
        DefaultTabController(
          length: categories.length,
          child: CustomTabBar(
            tabs: categories.map((category) {
              return Tab(text: category.value);
            }).toList(),
            onTap: (int index) {
              final category = MarketCategory.values[index];
              context.read<MarketsBloc>().add(
                MarketsCategoryChangedEvent(category: category),
              );
            },
          ),
        ),
        BlocBuilder<MarketsBloc, MarketsState>(
          builder: (context, state) {
            if (state is MarketsInitialState ||
                state is MarketsCategoryChangedLoadingState) {
              items = [];
              itemCount = 4;
            }
            if (state is MarketsSuccessState) {
              itemCount = state.data.items.length;
              items = state.data.items;
              paginationNotifier.value = MarketsPagination(
                hasNext: state.data.hasNext,
                nextCursor: state.data.nextCursor,
              );
            }
            if (state is MarketsCategoryChangedSuccessState) {
              itemCount = state.data.items.length;
              items = state.data.items;
              paginationNotifier.value = MarketsPagination(
                hasNext: state.data.hasNext,
                nextCursor: state.data.nextCursor,
              );
            }
            if (state is MarketsLoadMoreSuccessState) {
              items += state.data.items;
              itemCount += state.data.items.length;
              paginationNotifier.value = MarketsPagination(
                hasNext: state.data.hasNext,
                nextCursor: state.data.nextCursor,
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 88),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.92,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (BuildContext context, int index) {
                if (state is MarketsInitialState ||
                    state is MarketsCategoryChangedLoadingState) {
                  return CurrencyCard.loading(themeData: themeData);
                }
                if (state is MarketsSuccessState ||
                    state is MarketsCategoryChangedSuccessState ||
                    state is MarketsLoadMoreSuccessState) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        opaque: false,
                        barrierDismissible: true,
                        maintainState: true,
                        barrierColor: Colors.black38,
                        transitionDuration: const Duration(milliseconds: 450),
                        reverseTransitionDuration: const Duration(
                          milliseconds: 450,
                        ),
                        pageBuilder: (context, an, an2) {
                          return DetailDialog(
                            themeData: themeData,
                            assetSymbol: items[index].symbol,
                            assetName: items[index].name,
                            assetFlag: items[index].iconPath,
                            assetPrice: items[index].price.toString(),
                            assetChangePercent: items[index].changePercent
                                .toString(),
                          );
                        },
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              final curvedAnimation = CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                                reverseCurve: Curves.easeInCubic,
                              );
                              return AnimatedBuilder(
                                animation: curvedAnimation,
                                builder: (context, child) {
                                  final blur = Tween<double>(
                                    begin: 0,
                                    end: 6.5,
                                  ).evaluate(curvedAnimation);
                                  return BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: blur,
                                      sigmaY: blur,
                                    ),
                                    child: FadeTransition(
                                      opacity: curvedAnimation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: child,
                              );
                            },
                      ),
                    ),
                    child: Hero(
                      tag: items[index].symbol,
                      child: CurrencyCard.data(
                        themeData: themeData,
                        assetSymbol: items[index].symbol,
                        assetName: items[index].name,
                        assetFlag: items[index].iconPath,
                        assetPrice: items[index].price.toString(),
                        assetChangePercent: items[index].changePercent
                            .toString(),
                      ),
                    ),
                  );
                }
                if (state is MarketsErrorState ||
                    state is MarketsCategoryChangedErrorState) {
                  return Text("category or initial Api error");
                }
                if (state is MarketsLoadMoreErrorState) {
                  return Text("Load more Api error");
                }
                debugPrint(state.toString());
                return Text("Unknown error");
              },
            );
          },
        ),
      ],
    );
  }
}
