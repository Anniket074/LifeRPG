import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/user_provider.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  bool _animationDone = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animationDone = true;
        _tryNavigate();
      }
    });

    // Listen for UserProvider to finish loading
    final userProvider = context.read<UserProvider>();
    if (userProvider.isLoaded) {
      // Already loaded (unlikely but possible)
      _tryNavigate();
    } else {
      userProvider.addListener(_onUserProviderChanged);
    }
  }

  void _onUserProviderChanged() {
    final userProvider = context.read<UserProvider>();
    if (userProvider.isLoaded) {
      userProvider.removeListener(_onUserProviderChanged);
      _tryNavigate();
    }
  }

  void _tryNavigate() {
    if (!_animationDone || _hasNavigated || !mounted) return;
    final userProvider = context.read<UserProvider>();
    if (!userProvider.isLoaded) return;

    _hasNavigated = true;
    final user = userProvider.user;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            user == null ? const OnboardingScreen() : const HomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Darkest void
      body: Stack(
        children: [
          // Subtle radial background glow
          Center(
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primary.withOpacity(0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 48.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Spacer(),
                    Column(
                      children: [
                        // Explore Icon with glow
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primary.withOpacity(0.2),
                                    Colors.transparent,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                            ),
                            Container(
                              width: 144,
                              height: 144,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.surfaceContainerHigh,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.8),
                                    blurRadius: 50,
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.1),
                                    blurRadius: 1,
                                    spreadRadius:
                                        -1, // Inner subtle stroke trick
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.explore,
                                  size: 96, color: AppTheme.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),

                        // QUEST title
                        Text(
                          'QUEST',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                  fontSize: 64,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -2.0,
                                  shadows: [
                                Shadow(
                                  color: AppTheme.primary.withOpacity(0.4),
                                  blurRadius: 30,
                                ),
                              ]),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Loading bar
                    Column(
                      children: [
                        Container(
                          width: 200,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            children: [
                              AnimatedBuilder(
                                  animation: _controller,
                                  builder: (context, child) {
                                    return Container(
                                      width: 200 * _controller.value,
                                      height: 6,
                                      decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                              colors: [
                                                AppTheme.primary,
                                                AppTheme.primaryContainer
                                              ]),
                                          borderRadius:
                                              BorderRadius.circular(9999),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.primary
                                                  .withOpacity(0.6),
                                              blurRadius: 15,
                                            )
                                          ]),
                                    );
                                  })
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'INITIALIZING',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.outline,
                                    letterSpacing: 3.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
