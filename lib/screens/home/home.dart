import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/main.dart';
import 'package:flutter_application/screens/home/home_assets_grid_view.dart';
import 'package:flutter_application/screens/home/home_header.dart';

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
      floatingActionButton: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: TextField(
          decoration: InputDecoration(
            hintText: "Search Your Currency",
            hintStyle: TextStyle(color: secondryTextColor),
            prefixIcon: Icon(Icons.search, color: secondryTextColor),
            fillColor: Color.fromARGB(255, 243, 243, 243),
            filled: true,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
              borderSide: BorderSide(width: 0, color: secondryTextColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
              borderSide: BorderSide(width: 0, color: secondryTextColor),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          ListView(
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
                      Colors.white,
                      Colors.white.withValues(alpha: .9),
                      Colors.white.withValues(alpha: 0),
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
                      Colors.white,
                      Colors.white.withValues(alpha: .9),
                      Colors.white.withValues(alpha: 0),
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
