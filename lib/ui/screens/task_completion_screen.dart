import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';
import 'home_screen.dart';

class TaskCompletionScreen extends StatelessWidget {
  final AppTask task;
  final int xpEarned;

  const TaskCompletionScreen(
      {Key? key, required this.task, required this.xpEarned})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<UserProvider>(builder: (context, userProvider, child) {
        final user = userProvider.user;
        if (user == null) return const SizedBox.shrink();

        final progress = userProvider.xpProgress;
        final currentLevel = userProvider.level;
        final xpStatus = userProvider.xpStatusString;

        return Stack(
          children: [
            // Ambient Glow Layer
            Positioned(
              top: 0,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.3),
                    radius: 0.8,
                    colors: [
                      AppTheme.secondaryContainer.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 0.5),
                    radius: 0.8,
                    colors: [
                      AppTheme.primaryContainer.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 48.0),
                child: Column(
                  children: [
                    const Spacer(),
                    // Header Section
                    Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  AppTheme.secondaryContainer.withOpacity(0.25),
                              border: Border.all(
                                  color: AppTheme.secondary.withOpacity(0.4)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.secondary.withOpacity(0.4),
                                  blurRadius: 50,
                                ),
                              ]),
                          child: const Center(
                            child: Icon(Icons.check_circle,
                                size: 64, color: AppTheme.secondary),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Quest Complete!',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  shadows: [
                                Shadow(
                                  color: Colors.white.withOpacity(0.1),
                                  blurRadius: 15,
                                ),
                              ]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.title,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 48),

                    // Reward Section
                    Column(
                      children: [
                        Text(
                          '+$xpEarned XP',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                  fontSize: 72,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.tertiary,
                                  letterSpacing: -2.0,
                                  shadows: [
                                Shadow(
                                  color: AppTheme.tertiary.withOpacity(0.6),
                                  blurRadius: 30,
                                ),
                              ]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'EXPERIENCE GAINED',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.tertiaryFixedDim,
                                    letterSpacing: 2.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 48),

                    // Level Up Card / Current Level
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                          color:
                              AppTheme.surfaceContainerLowest.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppTheme.outlineVariant.withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 64,
                              offset: const Offset(0, 24),
                            ),
                          ]),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.primary,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.4),
                                    blurRadius: 20,
                                  ),
                                ]),
                            child: Center(
                              child: Text(
                                currentLevel.toString(),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: AppTheme.onPrimary,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Level',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: AppTheme.primaryFixed,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'You are progressing nicely!',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.leaderboard,
                              size: 40, color: AppTheme.primary),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // XP Progress Bar
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Level $currentLevel',
                                style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold)),
                            Text(xpStatus,
                                style: const TextStyle(
                                    color: AppTheme.onSurfaceVariant)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.05)),
                          ),
                          child: Row(
                            children: [
                              Flexible(
                                flex: (progress * 100).toInt(),
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(9999),
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppTheme.primary,
                                          AppTheme.secondary
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                            color: AppTheme.primary
                                                .withOpacity(0.6),
                                            blurRadius: 15),
                                      ]),
                                ),
                              ),
                              Flexible(
                                flex: ((1.0 - progress) * 100)
                                    .toInt()
                                    .clamp(0, 100),
                                child: Container(),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Action Section
                    InkWell(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                      borderRadius: BorderRadius.circular(9999),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9999),
                            gradient: const LinearGradient(
                              colors: [
                                AppTheme.primary,
                                AppTheme.primaryContainer
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppTheme.primaryContainer.withOpacity(0.4),
                                blurRadius: 40,
                                offset: const Offset(0, 12),
                              ),
                            ]),
                        child: Center(
                          child: Text(
                            'Continue',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppTheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
