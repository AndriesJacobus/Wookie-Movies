import 'package:flutter/material.dart';
import 'dart:async';

class AnimatedContainerWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Decoration? decoration;
  final BoxConstraints? constraints;
  final AlignmentGeometry alignment;
  final bool animateOnInit;

  const AnimatedContainerWidget({
    Key? key,
    required this.child,
    this.duration = const Duration(milliseconds: 500),
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.decoration,
    this.constraints,
    this.alignment = Alignment.center,
    this.animateOnInit = true,
  }) : super(key: key);

  @override
  State<AnimatedContainerWidget> createState() =>
      _AnimatedContainerWidgetState();
}

class _AnimatedContainerWidgetState extends State<AnimatedContainerWidget> {
  bool _isVisible = false;
  Timer? _animationTimer;

  @override
  void initState() {
    super.initState();
    if (widget.animateOnInit) {
      _animationTimer = Timer(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _isVisible = true;
          });
        }
      });
    } else {
      _isVisible = true;
    }
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use a simpler approach with AnimatedSlide instead of transforms
    // which can cause alignment inconsistencies
    return AnimatedOpacity(
      duration: widget.duration,
      opacity: _isVisible ? 1.0 : 0.0,
      child: AnimatedSlide(
        duration: widget.duration,
        curve: Curves.easeInOut,
        offset: _isVisible ? Offset.zero : const Offset(0, 0.2),
        child: Container(
          padding: widget.padding,
          margin: widget.margin,
          decoration: widget.decoration,
          constraints: widget.constraints,
          alignment: widget.alignment,
          child: widget.child,
        ),
      ),
    );
  }
}
