import 'package:flutter/material.dart';
import 'package:flutter_application/screens/detail/detail_dialog.dart';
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
              barrierColor: Colors.black54,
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
                    return FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.bounceInOut,
                      ),
                      child: child,
                    );
                  },
            ),
          ),
          child: Hero(
            tag: tags[index],
            child:CurrencyCard(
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
