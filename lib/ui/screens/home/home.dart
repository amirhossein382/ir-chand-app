import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/screens/home/home_assets_grid_view.dart';
import 'package:flutter_application/ui/screens/home/home_float_action.dart';
import 'package:flutter_application/ui/screens/home/home_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
          ListView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(24, topPadding, 24, bottomPadding),
            children: [
              HomeHeader(themeData: themeData, currentTime: currentTime),
              const SizedBox(height: 32),
              CurrencyCard(
                themeData: themeData,
                assetSymbol: 'USD',
                assetName: 'USD Dollar',
                assetFlag: '',
                assetPrice: '130,000',
                assetChangePercent: '0.5%',
                withChart: true,
              ),
              const SizedBox(height: 32),
              const DefaultTabController(
                length: 4,
                child: CustomTabBar(
                  tabs: [
                    Tab(text: "All"),
                    Tab(text: "Currencies"),
                    Tab(text: "Gold"),
                    Tab(text: "Crypto"),
                  ],
                ),
              ),
              // const SizedBox(height: 8),
              HomeAssetsGridView(themeData: themeData),
            ],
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
