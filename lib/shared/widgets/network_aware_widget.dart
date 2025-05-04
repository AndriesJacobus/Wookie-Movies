import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkAwareWidget extends StatefulWidget {
  final Widget child;
  final bool showOfflineStatus;
  final Connectivity? connectivity;

  const NetworkAwareWidget({
    Key? key,
    required this.child,
    this.showOfflineStatus = true,
    this.connectivity,
  }) : super(key: key);

  @override
  State<NetworkAwareWidget> createState() => _NetworkAwareWidgetState();
}

class _NetworkAwareWidgetState extends State<NetworkAwareWidget>
    with SingleTickerProviderStateMixin {
  late final Connectivity _connectivity;
  bool _isOnline = true;
  bool _bannerVisible = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Use provided connectivity instance or create a new one
    _connectivity = widget.connectivity ?? Connectivity();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    // Check connectivity immediately
    _checkConnectivity();

    // Setup listener for connectivity changes
    _setupConnectivityListener();

    // Add listener to animation controller to handle visibility
    _controller.addStatusListener(_animationStatusListener);
  }

  void _animationStatusListener(AnimationStatus status) {
    // When animation is dismissed (completely reversed), hide the banner
    if (status == AnimationStatus.dismissed && mounted) {
      setState(() {
        _bannerVisible = false;
      });
    }
  }

  Future<void> _checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (mounted) {
        _updateConnectionStatus(result);
      }
    } catch (e) {
      // Handle connectivity check errors silently
      debugPrint('Connectivity check error: $e');
    }
  }

  void _setupConnectivityListener() {
    _connectivity.onConnectivityChanged.listen((result) {
      if (mounted) {
        _updateConnectionStatus(result);
      }
    });
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    final wasOnline = _isOnline;
    final isOnline = result != ConnectivityResult.none;

    if (wasOnline != isOnline) {
      setState(() {
        _isOnline = isOnline;
      });

      if (!_isOnline) {
        // Show the offline banner
        setState(() {
          _bannerVisible = true;
        });
        _controller.forward();
      } else {
        // Begin hiding the banner
        _controller.reverse();
        // Banner will be hidden via the animation status listener
      }
    }
  }

  void _hideBanner() {
    _controller.reverse();
    // The animation status listener will handle setting _bannerVisible to false
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_animationStatusListener);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          widget.child,
          if (widget.showOfflineStatus && _bannerVisible)
            Positioned(
              left: 0,
              right: 0,
              // Position it at top of the content area, not overlapping AppBar
              top: MediaQuery.of(context).padding.top + kToolbarHeight,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1),
                  end: Offset.zero,
                ).animate(_animation),
                child: FadeTransition(
                  opacity: _animation,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    color: Colors.red.shade700,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Offline Mode - Viewing Cached Content',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Replace IconButton with a more test-friendly button
                        TextButton(
                          key: const Key('offline_close_button'),
                          onPressed: _hideBanner,
                          style: TextButton.styleFrom(
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.all(5),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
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
