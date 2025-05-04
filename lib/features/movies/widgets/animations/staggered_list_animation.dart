import 'package:flutter/material.dart';
import 'dart:async';

class StaggeredListAnimation extends StatefulWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Duration delay;
  final Axis scrollDirection;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  const StaggeredListAnimation({
    Key? key,
    required this.itemCount,
    required this.itemBuilder,
    this.delay = const Duration(milliseconds: 50),
    this.scrollDirection = Axis.vertical,
    this.physics,
    this.padding,
  }) : super(key: key);

  @override
  State<StaggeredListAnimation> createState() => _StaggeredListAnimationState();
}

class _StaggeredListAnimationState extends State<StaggeredListAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final List<Animation<double>> _animations = [];
  Timer? _animationStartTimer;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    for (int i = 0; i < widget.itemCount; i++) {
      final start = i * widget.delay.inMilliseconds / 1000;
      final end = start + 0.5; // animation duration for each item

      // Create Interval directly as the curve
      final intervalCurve = Interval(
        start.clamp(0.0, 1.0),
        end.clamp(0.0, 1.0),
        curve: Curves.easeInOut,
      );

      _animations.add(Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: intervalCurve,
        ),
      ));
    }

    // Start animation after a short delay
    _animationStartTimer = Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void didUpdateWidget(StaggeredListAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle item count changes
    if (oldWidget.itemCount != widget.itemCount) {
      _animations.clear();

      for (int i = 0; i < widget.itemCount; i++) {
        final start = i * widget.delay.inMilliseconds / 1000;
        final end = start + 0.5;

        // Create Interval directly as the curve
        final intervalCurve = Interval(
          start.clamp(0.0, 1.0),
          end.clamp(0.0, 1.0),
          curve: Curves.easeInOut,
        );

        _animations.add(Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: intervalCurve,
          ),
        ));
      }

      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationStartTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: widget.scrollDirection,
      physics: widget.physics,
      padding: widget.padding,
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        if (index < _animations.length) {
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                  widget.scrollDirection == Axis.horizontal
                      ? 30 * (1 - _animations[index].value)
                      : 0,
                  widget.scrollDirection == Axis.vertical
                      ? 30 * (1 - _animations[index].value)
                      : 0,
                ),
                child: Opacity(
                  opacity: _animations[index].value,
                  child: child,
                ),
              );
            },
            child: widget.itemBuilder(context, index),
          );
        }
        return widget.itemBuilder(context, index);
      },
    );
  }
}
