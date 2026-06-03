import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_application/common/chart.dart';

class CustomCard extends StatelessWidget {
  const CustomCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      color: Colors.white,
      elevation: 4.3,
      margin: .zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class CustomCircularAvatar extends StatelessWidget {
  const CustomCircularAvatar({super.key, this.width = 40});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.deepPurple,
      ),
    );
  }
}

class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    super.key,
    required this.themeData,
    required this.assetSymbol,
    required this.assetName,
    required this.assetFlag,
    required this.assetPrice,
    required this.assetChangePercent,
    this.withChart = false,
  });

  final ThemeData themeData;
  final bool withChart;
  final String assetSymbol;
  final String assetName;
  final String assetFlag;
  final String assetPrice;
  final String assetChangePercent;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: .start,
        // mainAxisAlignment: .spaceBetween,
        children: [
          Row(
            spacing: 8,
            children: [
              const CustomCircularAvatar(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
            ],
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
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
            ],
          ),

          if (withChart) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Chart(
                chartHeight: 85,
                chartPonits: [
                  ChartDataPoint(value: 16),
                  ChartDataPoint(value: 6),
                  ChartDataPoint(value: 8.5),
                  ChartDataPoint(value: 18),
                  ChartDataPoint(value: 2),
                  ChartDataPoint(value: 3.8),
                  ChartDataPoint(value: 8),
                  ChartDataPoint(value: 9.35),
                  ChartDataPoint(value: 9),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CurveRectTween extends RectTween {
  CurveRectTween({super.begin, super.end, required this.curve});
  final Curve curve;

  @override
  Rect lerp(double t) {
    return super.lerp(curve.transform(t))!;
  }
}

class ChartSkeleton extends StatelessWidget {
  final double height;
  const ChartSkeleton({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class CustomSegments extends StatefulWidget {
  const CustomSegments({super.key, required this.themeData});

  final ThemeData themeData;

  @override
  State<CustomSegments> createState() => _CustomSegmentsState();
}

class _CustomSegmentsState extends State<CustomSegments> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 243, 243, 243),
        borderRadius: .circular(24),
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = 0;
              });
            },
            child: CustomSegmentItem(
              selectedIndex: selectedIndex,
              widget: widget,
              index: 0,
              label: '1 Day',
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = 1;
              });
            },
            child: CustomSegmentItem(
              selectedIndex: selectedIndex,
              widget: widget,
              index: 1,
              label: '1 Week',
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = 2;
              });
            },
            child: CustomSegmentItem(
              selectedIndex: selectedIndex,
              widget: widget,
              index: 2,
              label: '1 Month',
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = 3;
              });
            },
            child: CustomSegmentItem(
              selectedIndex: selectedIndex,
              widget: widget,
              index: 3,
              label: '1 Year',
            ),
          ),
        ],
      ),
    );
  }
}

class CustomSegmentItem extends StatefulWidget {
  const CustomSegmentItem({
    super.key,
    required this.selectedIndex,
    required this.widget,
    required this.index,
    required this.label,
  });

  final int index;
  final int selectedIndex;
  final String label;
  final CustomSegments widget;

  @override
  State<CustomSegmentItem> createState() => _CustomSegmentItemState();
}

class _CustomSegmentItemState extends State<CustomSegmentItem> {
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: widget.selectedIndex == widget.index
          ? const .symmetric(vertical: 8, horizontal: 16)
          : null,
      decoration: BoxDecoration(
        boxShadow: widget.selectedIndex == widget.index
            ? const [BoxShadow(color: Colors.black26, blurRadius: 8)]
            : null,
        borderRadius: .circular(24),
        color: widget.selectedIndex == widget.index ? Colors.white : null,
      ),
      child: Text(
        widget.label,
        style: widget.widget.themeData.textTheme.bodyMedium,
      ),
    );
  }
}
