import 'package:flutter/material.dart';
import 'dart:math' as math;

class CrawlingTextAnimation extends StatefulWidget {
  final String text;
  final TextStyle? textStyle;
  final Duration duration;
  final VoidCallback? onAnimationComplete;

  const CrawlingTextAnimation({
    Key? key,
    required this.text,
    this.textStyle,
    this.duration = const Duration(seconds: 30),
    this.onAnimationComplete,
  }) : super(key: key);

  @override
  State<CrawlingTextAnimation> createState() => _CrawlingTextAnimationState();
}

class _CrawlingTextAnimationState extends State<CrawlingTextAnimation>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _controller;
  late Animation<double> _animation;
  double _textHeight = 1000.0; // Initial estimate, will be calculated later
  final GlobalKey _textKey = GlobalKey();
  final _random = math.Random();
  bool _isPaused = false; // Track pause state
  bool _showTooltip = true; // Show tooltip initially

  // Pre-generate star data to keep it consistent between rebuilds
  final List<StarData> _stars = [];
  bool _starsGenerated = false;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();

    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    // Wait for the first frame to calculate text height
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _calculateTextHeight();

      // Now that we have the text height, setup the animation
      _animation = Tween<double>(
        begin: 0.0,
        end: _textHeight + MediaQuery.of(context).size.height,
      ).animate(_controller);

      // Subscribe to animation updates to scroll the view
      _controller.addListener(_updateScrollPosition);

      // Start animation immediately
      _controller.forward();

      // Hide the tooltip after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _showTooltip = false;
          });
        }
      });
    });

    // Listen for animation completion
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          widget.onAnimationComplete != null) {
        widget.onAnimationComplete!();
      }
    });
  }

  // Generate stars data once and store in a list
  void _generateStarsIfNeeded(double width, double height) {
    if (_starsGenerated) return;

    _stars.clear();
    for (int i = 0; i < 250; i++) {
      // Completely random positions
      final double left = _random.nextDouble() * width;
      final double top = _random.nextDouble() * height;

      // Create star size categories - small, medium, large
      final double sizeFactor = _random.nextDouble();
      final double size;
      bool hasGlare = false;

      if (sizeFactor > 0.95) {
        // Large stars (5% chance)
        size = 3.0 + _random.nextDouble() * 2.0;
        hasGlare = true;
      } else if (sizeFactor > 0.80) {
        // Medium stars (15% chance)
        size = 2.0 + _random.nextDouble() * 1.0;
        hasGlare = _random.nextBool();
      } else {
        // Small stars (80% chance)
        size = 0.8 + _random.nextDouble() * 1.2;
      }

      // More realistic star colors with varying probabilities
      final Color starColor;
      final int colorChance = _random.nextInt(20);

      if (colorChance == 0) {
        // Red stars - 1/20 chance (5%)
        starColor = HSVColor.fromAHSV(
          1.0,
          0.0 + _random.nextDouble() * 10.0,
          0.1 + _random.nextDouble() * 0.2,
          0.9 + _random.nextDouble() * 0.1,
        ).toColor();
      } else if (colorChance == 1) {
        // Blue stars - 1/20 chance (5%)
        starColor = HSVColor.fromAHSV(
          1.0,
          210.0 + _random.nextDouble() * 30.0,
          0.1 + _random.nextDouble() * 0.3,
          0.9 + _random.nextDouble() * 0.1,
        ).toColor();
      } else {
        // White stars with slight blue tint - 18/20 chance (90%)
        final double brightness = 0.7 + _random.nextDouble() * 0.3;
        starColor = Color.fromRGBO(
          (255 * brightness).round(),
          (255 * brightness).round(),
          (255 * (brightness + _random.nextDouble() * 0.05)).round(),
          1.0,
        );
      }

      double glareLength = 0.0;
      if (hasGlare) {
        glareLength = size * (1.5 + _random.nextDouble());
      }

      _stars.add(StarData(
        left: left,
        top: top,
        size: size,
        color: starColor,
        hasGlare: hasGlare,
        glareLength: glareLength,
        glareWidth: hasGlare ? size * 0.2 : 0.0,
        hasDiagonalGlare: size > 4.0,
      ));
    }

    _starsGenerated = true;
  }

  void _calculateTextHeight() {
    final RenderBox? renderBox =
        _textKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      setState(() {
        _textHeight = renderBox.size.height;
      });
    }
  }

  void _updateScrollPosition() {
    if (_controller.isAnimating && mounted) {
      _scrollController.jumpTo(_animation.value);
    }
  }

  // Toggle between play and pause
  void _togglePlayPause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _controller.stop(); // Pause the animation
      } else {
        _controller.forward(); // Resume the animation
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateScrollPosition);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Create randomly placed stars with varying sizes using pre-generated data
  Widget _buildStarsBackground() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Generate stars data once
        _generateStarsIfNeeded(constraints.maxWidth, constraints.maxHeight);

        // Build stars from pre-generated data
        return Stack(
          children: _stars.map((star) {
            if (star.hasGlare) {
              return Positioned(
                left: star.left,
                top: star.top,
                child: _buildStarWithGlare(star),
              );
            } else {
              return Positioned(
                left: star.left,
                top: star.top,
                child: Container(
                  width: star.size,
                  height: star.size,
                  decoration: BoxDecoration(
                    color: star.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: star.color.withOpacity(0.4),
                        blurRadius: star.size * 0.8,
                        spreadRadius: star.size * 0.3,
                      ),
                    ],
                  ),
                ),
              );
            }
          }).toList(),
        );
      },
    );
  }

  // Creates a star with a "+" glare effect using pre-generated data
  Widget _buildStarWithGlare(StarData star) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Base star circle
        Container(
          width: star.size,
          height: star.size,
          decoration: BoxDecoration(
            color: star.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: star.color.withOpacity(0.5),
                blurRadius: star.size * 1.0,
                spreadRadius: star.size * 0.4,
              ),
              BoxShadow(
                color: star.color.withOpacity(0.2),
                blurRadius: star.size * 2.0,
                spreadRadius: star.size * 0.2,
              ),
            ],
          ),
        ),

        // Horizontal glare line
        Container(
          width: star.glareLength,
          height: star.glareWidth,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(star.glareWidth / 2),
          ),
        ),

        // Vertical glare line
        Container(
          width: star.glareWidth,
          height: star.glareLength,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(star.glareWidth / 2),
          ),
        ),

        // Diagonal glares for larger stars
        if (star.hasDiagonalGlare) ...[
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: star.glareLength * 0.7,
              height: star.glareWidth * 0.7,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(star.glareWidth / 2),
              ),
            ),
          ),
          Transform.rotate(
            angle: 3 * math.pi / 4,
            child: Container(
              width: star.glareLength * 0.7,
              height: star.glareWidth * 0.7,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(star.glareWidth / 2),
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: _togglePlayPause, // Toggle play/pause on tap
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main container with rounded corners
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0), // Rounded corners
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  // Stars background
                  _buildStarsBackground(),

                  // Center the transform for proper alignment
                  Center(
                    child: Transform(
                      // Increase slant/perspective effect
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001) // Increased perspective
                        ..rotateX(-math.pi / 5), // More pronounced angle
                      alignment: Alignment.center,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Drastically reduced initial space so text appears much faster
                            SizedBox(height: size.height * 0.2),

                            // The actual text content
                            ClipRect(
                              child: Container(
                                key: _textKey,
                                width: size.width * 0.85,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0),
                                child: Text(
                                  widget.text,
                                  style: widget.textStyle ??
                                      TextStyle(
                                        color: const Color(
                                            0xFFFFE81F), // Star Wars yellow
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        height: 1.5,
                                        letterSpacing: 1.2,
                                        shadows: [
                                          // Enhanced white shadow with 0.8 opacity
                                          Shadow(
                                            blurRadius: 4.0,
                                            color:
                                                Colors.white.withOpacity(0.8),
                                            offset: const Offset(0, 0),
                                          ),
                                          // Additional shadow for more glow effect
                                          Shadow(
                                            blurRadius: 2.0,
                                            color:
                                                Colors.white.withOpacity(0.6),
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),

                            // Space at the bottom (to scroll into)
                            SizedBox(height: size.height * 2),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Add a fading gradient at the bottom to enhance the effect
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.black,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Add a fading gradient at the top to fade out text as it exits
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 70,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.black,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Display play/pause indicator when tapped
                  if (_isPaused)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          color: Colors.white.withOpacity(0.8),
                          size: 40,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Tooltip that shows for the first 2 seconds
          if (_showTooltip)
            Positioned(
              bottom: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFFE81F),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.touch_app,
                      color: Colors.white.withOpacity(0.9),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      "Tap to pause",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Star data class to store pre-generated star information
class StarData {
  final double left;
  final double top;
  final double size;
  final Color color;
  final bool hasGlare;
  final double glareLength;
  final double glareWidth;
  final bool hasDiagonalGlare;

  StarData({
    required this.left,
    required this.top,
    required this.size,
    required this.color,
    required this.hasGlare,
    required this.glareLength,
    required this.glareWidth,
    required this.hasDiagonalGlare,
  });
}
