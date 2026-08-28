import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application/ui/screens/detail/detail_dialog.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/screens/home/bloc/home_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeAssetsGridView extends StatelessWidget {
  const HomeAssetsGridView({super.key, required this.themeData});

  final ThemeData themeData;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final itemCount = state is HomeSuccessState
            ? state.markets.items.length
            : 4;
        final items = state is HomeSuccessState ? state.markets.items : [];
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
            if (state is HomeInitialState) {
              return CurrencyCard.loading(themeData: themeData);
            }
            if (state is HomeSuccessState) {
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
                        assetChangePercent: items[index].changePercent.toString(),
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
                    assetChangePercent: items[index].changePercent.toString(),
                  ),
                ),
              );
            }
            if (state is HomeErrorState) {
              return Text(state.error);
            }
            return Text("Unknown error");
          },
        );
      },
    );
  }
}
