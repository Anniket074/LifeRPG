import 'package:flutter/material.dart';
import '../../core/theme.dart';

class BattlesScreen extends StatelessWidget {
  const BattlesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.secondary.withOpacity(0.1),
                  border:
                      Border.all(color: AppTheme.secondary.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                        color: AppTheme.secondary.withOpacity(0.2),
                        blurRadius: 40)
                  ],
                ),
                child: const Icon(Icons.sports_kabaddi,
                    size: 64, color: AppTheme.secondary),
              ),
              const SizedBox(height: 32),
              Text(
                'Arena Under Construction',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Soon you will be able to challenge other adventurers and boss monsters. Train hard until the gates open.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 48),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                      color: AppTheme.outlineVariant.withOpacity(0.1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hourglass_empty,
                        color: AppTheme.tertiary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Coming in Season 2',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
