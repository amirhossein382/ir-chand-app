import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application/ui/screens/detail/detail_dialog.dart';
import 'package:flutter_application/common/widgets.dart';

const tags = ["USD", "ERU", "TTR", "RIAL", "USDT"];

class HomeAssetsGridView extends StatelessWidget {
  const HomeAssetsGridView({super.key, required this.themeData});

  final ThemeData themeData;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 88),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tags.length,
      itemBuilder: (BuildContext context, int index) {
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
              reverseTransitionDuration: const Duration(milliseconds: 450),
              pageBuilder: (context, an, an2) {
                return DetailDialog(
                  themeData: themeData,
                  assetSymbol: tags[index],
                  assetName: 'USD Dollar',
                  assetFlag: '',
                  assetPrice: '130,000',
                  assetChangePercent: '0.5%',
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
                          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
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
            tag: tags[index],
            child: CurrencyCard.data(
              themeData: themeData,
              assetSymbol: tags[index],
              assetName: 'USD Dollar',
              assetFlag: '',
              assetPrice: '130,000',
              assetChangePercent: '0.5%',
            ),
          ),
        );
      },
    );
  }
}
