import 'package:flutter/material.dart';
import 'package:flutter_application/common/detail_dialog.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/main.dart';
import 'package:intl/intl.dart';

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "IrChand?",
                        style: themeData.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          Text(
                            "REAL TIME",
                            style: themeData.textTheme.titleSmall?.copyWith(
                              color: secondryTextColor,
                            ),
                          ),
                          Text(
                            DateFormat('HH:mm').format(currentTime),
                            style: themeData.textTheme.titleMedium?.copyWith(
                              color: secondryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    DateFormat('yyyy-MM-dd').format(currentTime),
                    style: themeData.textTheme.titleMedium?.copyWith(
                      color: secondryTextColor,
                    ),
                  ),
                ],
              ),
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
              DefaultTabController(
                length: 4,
                child: TabBar(
                  splashBorderRadius: BorderRadius.circular(24),
                  overlayColor: WidgetStatePropertyAll(Colors.grey.shade300),
                  splashFactory: InkSplash.splashFactory,
                  labelPadding: EdgeInsets.zero,
                  indicatorPadding: EdgeInsets.zero,
                  dividerHeight: 0,
                  tabAlignment: TabAlignment.fill,

                  indicator: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  labelColor: Colors.white,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: const [
                    Tab(text: "All"),
                    Tab(text: "Currencies"),
                    Tab(text: "Gold"),
                    Tab(text: "Crypto"),
                  ],
                ),
              ),
              // const SizedBox(height: 8),
              GridView(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 88),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.135,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        opaque: false,
                        barrierDismissible: true,
                        maintainState: true,
                        barrierColor: Colors.black54,
                        transitionDuration: const Duration(milliseconds: 450),
                        reverseTransitionDuration: const Duration(
                          milliseconds: 450,
                        ),
                        pageBuilder: (context, an, an2) {
                          return DetailDialog(
                            themeData: themeData,
                            assetSymbol: "USD",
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
                      tag: 'USD',
                      child: CurrencyCard(
                        themeData: themeData,
                        assetSymbol: 'USD',
                        assetName: 'USD Dollar',
                        assetFlag: '',
                        assetPrice: '130,000',
                        assetChangePercent: '0.5%',
                      ),
                    ),
                  ),
                  CurrencyCard(
                    themeData: themeData,
                    assetSymbol: 'USD',
                    assetName: 'USD Dollar',
                    assetFlag: '',
                    assetPrice: '130,000',
                    assetChangePercent: '0.5%',
                  ),
                  CurrencyCard(
                    themeData: themeData,
                    assetSymbol: 'USD',
                    assetName: 'USD Dollar',
                    assetFlag: '',
                    assetPrice: '130,000',
                    assetChangePercent: '0.5%',
                  ),
                  CurrencyCard(
                    themeData: themeData,
                    assetSymbol: 'USD',
                    assetName: 'USD Dollar',
                    assetFlag: '',
                    assetPrice: '130,000',
                    assetChangePercent: '0.5%',
                  ),
                  CurrencyCard(
                    themeData: themeData,
                    assetSymbol: 'USD',
                    assetName: 'USD Dollar',
                    assetFlag: '',
                    assetPrice: '130,000',
                    assetChangePercent: '0.5%',
                  ),
                  CurrencyCard(
                    themeData: themeData,
                    assetSymbol: 'USD',
                    assetName: 'USD Dollar',
                    assetFlag: '',
                    assetPrice: '130,000',
                    assetChangePercent: '0.5%',
                  ),
                ],
              ),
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
