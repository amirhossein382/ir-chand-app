import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_application/common/widgets.dart';
import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeFloatAction extends StatelessWidget {
  const HomeFloatAction({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        children: [
          Expanded(child: ElevatedTextField()),
          MoreMenuButton(),
        ],
      ),
    );
  }
}

class MoreMenuButton extends StatefulWidget {
  const MoreMenuButton({super.key});

  @override
  State<MoreMenuButton> createState() => _MoreMenuButtonState();
}

class _MoreMenuButtonState extends State<MoreMenuButton>
    with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;

  late final AnimationController _controller;

  late final Animation<double> _scaleAnimation;
  late final Animation<double> _blurAnimation;
  late final Animation<double> _barrierAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 200),
    );

    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _scaleAnimation = Tween<double>(
      begin: 0,
      end: 1.0,
    ).animate(curvedAnimation);

    // Background blur
    _blurAnimation = Tween<double>(begin: 0.0, end: 7.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    // Background dark/white overlay
    _barrierAnimation = Tween<double>(begin: 0.0, end: 0.10).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
    );
  }

  void _toggleMenu() {
    if (_overlayEntry != null) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    if (_overlayEntry != null) return;

    final renderBox = context.findRenderObject() as RenderBox;

    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    final screenSize = MediaQuery.of(context).size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _closeMenu,
                    behavior: HitTestBehavior.opaque,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: _blurAnimation.value,
                        sigmaY: _blurAnimation.value,
                      ),
                      child: Container(
                        color: Colors.black.withValues(
                          alpha: _barrierAnimation.value,
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  left: position.dx,
                  top: position.dy,
                  width: size.width,
                  height: size.height,
                  child: ElevatedButton(
                    onPressed: _closeMenu,
                    child: const Icon(CupertinoIcons.ellipsis_vertical),
                  ),
                ),

                Positioned(
                  bottom: screenSize.height - position.dy + 8,
                  right: screenSize.width - position.dx - size.width,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    alignment: Alignment.bottomRight,
                    child: _buildMenu(context: context),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);

    _controller.forward(from: 0);
  }

  Future<void> _closeMenu() async {
    if (_overlayEntry == null) return;

    await _controller.reverse();

    if (!mounted) return;

    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildButton({required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      child: const Icon(CupertinoIcons.ellipsis_vertical),
    );
  }

  Widget _buildMenu({required BuildContext context}) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 180,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          // border: Border.all(color: const Color(0xFFE5E5E5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 20,
              spreadRadius: 0,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                context.read<ThemeCubit>().toggleTheme();
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    return Row(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 650),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            return RotationTransition(
                              turns: Tween<double>(
                                begin: 0.75,
                                end: 1,
                              ).animate(animation),
                              child: FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: Icon(
                            key: ValueKey(themeMode),
                            themeMode == ThemeMode.dark
                                ? CupertinoIcons.moon
                                : CupertinoIcons.sun_max,
                            size: 19,
                            color: context.read<ThemeCubit>().secondryTextColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        AnimatedSwitcher(
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          duration: const Duration(milliseconds: 650),
                          child: Text(
                            key: ValueKey(themeMode),
                            themeMode == ThemeMode.dark
                                ? "Dark Mode"
                                : "Light Mode",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildButton(onPressed: _toggleMenu);
  }
}
