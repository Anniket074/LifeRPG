import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';

class PlayerHeader extends StatelessWidget {
  const PlayerHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

    if (user == null) return const SizedBox.shrink();

    final int xpRequired = AppConstants.xpRequiredForLevel(user.level);
    final double progress = (user.currentXp / xpRequired).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top App Bar Area (Avatar + Name)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surfaceContainerHigh,
                    ),
                    child: const Icon(Icons.person,
                        size: 20, color: AppTheme.onSurface),
                  ),
                  const SizedBox(width: 12),
                  Text('Obsidian Odyssey',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: AppTheme.outline),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings coming soon!')),
                  );
                },
              )
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Main Player Stats
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Level & Streak
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${user.level}',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userProvider.careerTitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.onSurface.withOpacity(0.6)),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(9999),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05)),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.6),
                              blurRadius: 24)
                        ]),
                    child: Row(
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: AppTheme.tertiary, size: 20),
                        const SizedBox(width: 8),
                        Text('${user.streakDays} day streak',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    color: AppTheme.tertiary,
                                    fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                ],
              ),

              const SizedBox(height: 24),

              // XP Bar Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('CURRENT QUEST RANK',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                    color: AppTheme.outline,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5)),
                        RichText(
                            text: TextSpan(
                                text: '${user.currentXp} ',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.bold),
                                children: [
                              TextSpan(
                                  text: '/ $xpRequired XP',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                          color: AppTheme.outline,
                                          fontWeight: FontWeight.w500))
                            ]))
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width *
                                0.7 *
                                progress, // Approximation
                            height: 10,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9999),
                                gradient: const LinearGradient(colors: [
                                  AppTheme.primary,
                                  AppTheme.primaryContainer
                                ]),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppTheme.primary.withOpacity(0.4),
                                      blurRadius: 12)
                                ]),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Start Last Task Button
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primaryContainer.withOpacity(0.3),
                          blurRadius: 40,
                          offset: const Offset(0, 20))
                    ]),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Feature coming soon!')),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32.0, vertical: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Start Last Task',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                      color: AppTheme.onPrimary,
                                      fontWeight: FontWeight.w800)),
                          const Icon(Icons.arrow_forward,
                              color: AppTheme.onPrimary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
