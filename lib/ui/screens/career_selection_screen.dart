import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/user_provider.dart';
import 'home_screen.dart';

class CareerSelectionScreen extends StatefulWidget {
  const CareerSelectionScreen({Key? key}) : super(key: key);

  @override
  State<CareerSelectionScreen> createState() => _CareerSelectionScreenState();
}

class _CareerSelectionScreenState extends State<CareerSelectionScreen> {
  final _nameController = TextEditingController();
  int _selectedCareerIndex =
      1; // 1 = Tech, 2 = Fitness, 3 = Student, 4 = Freelance
  bool _isLoading = false;

  final List<Map<String, dynamic>> _careers = [
    {
      'id': 1,
      'title': 'Game Developer',
      'desc':
          'Craft immersive worlds and systems. Focus areas: coding, design, and narrative architecture.',
      'icon': Icons.terminal
    },
    {
      'id': 2,
      'title': 'Fitness',
      'desc':
          'Master your physical form. Focus areas: training routines, nutrition, and physical endurance.',
      'icon': Icons.fitness_center
    },
    {
      'id': 3,
      'title': 'Student',
      'desc':
          'Pursue knowledge relentlessly. Focus areas: study habits, research, and academic excellence.',
      'icon': Icons.school
    },
    {
      'id': 4,
      'title': 'Freelancer',
      'desc':
          'Forge your own independent empire. Focus areas: client acquisition, project management, and skills.',
      'icon': Icons.work
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.width * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.6,
              height: MediaQuery.of(context).size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.secondaryContainer.withOpacity(0.05),
              ),
            ),
          ),

          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 48.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Header Section
                      Column(
                        children: [
                          Text(
                            'Choose Your Path',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.0,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Select your primary calling to calibrate your journey. This choice will shape your initial quests and rewards.',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: AppTheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                      height: 1.5,
                                    ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Name Input (Added here so we have it)
                      TextField(
                        controller: _nameController,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Enter Your Adventurer Tag',
                          labelStyle:
                              TextStyle(color: AppTheme.onSurfaceVariant),
                          filled: true,
                          fillColor: AppTheme.surfaceContainerLow,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 20),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.05)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                                color: AppTheme.primary.withOpacity(0.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Bento Grid for Career Paths
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _careers.length,
                        itemBuilder: (context, index) {
                          final career = _careers[index];
                          final isSelected =
                              _selectedCareerIndex == career['id'];

                          return GestureDetector(
                            onTap: () => setState(
                                () => _selectedCareerIndex = career['id']),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.surfaceContainerHighest
                                    : AppTheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primary.withOpacity(0.3)
                                      : Colors.white.withOpacity(0.05),
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.6),
                                          blurRadius: 48,
                                          offset: const Offset(0, 24),
                                        )
                                      ]
                                    : [],
                              ),
                              child: Stack(
                                children: [
                                  if (isSelected)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: RadialGradient(
                                            colors: [
                                              AppTheme.primary.withOpacity(0.1),
                                              Colors.transparent
                                            ],
                                            radius: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (isSelected)
                                    Positioned(
                                      left: -24,
                                      top: -24,
                                      bottom: -24,
                                      width: 4,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppTheme.primary,
                                              AppTheme.primaryContainer
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                      ),
                                    ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                                color: isSelected
                                                    ? AppTheme.primary
                                                        .withOpacity(0.2)
                                                    : AppTheme
                                                        .surfaceContainerHighest,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isSelected
                                                      ? AppTheme.primary
                                                          .withOpacity(0.3)
                                                      : Colors.white
                                                          .withOpacity(0.05),
                                                )),
                                            child: Icon(
                                              career['icon'],
                                              color: isSelected
                                                  ? AppTheme.primary
                                                  : AppTheme.outline,
                                              size: 32,
                                            ),
                                          ),
                                          if (isSelected)
                                            const Icon(Icons.check_circle,
                                                color: AppTheme.primary,
                                                size: 32),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        career['title'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: isSelected
                                                  ? AppTheme.primary
                                                  : Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        career['desc'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppTheme.onSurfaceVariant,
                                              height: 1.5,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      // Primary Action
                      InkWell(
                        onTap: _isLoading
                            ? null
                            : () async {
                                if (_nameController.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Please enter an Adventurer Tag')),
                                  );
                                  return;
                                }

                                setState(() => _isLoading = true);

                                try {
                                  await context.read<UserProvider>().createUser(
                                        _nameController.text.trim(),
                                        _selectedCareerIndex,
                                      );
                                  if (!mounted) return;
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const HomeScreen()),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  setState(() => _isLoading = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Error creating profile: $e')),
                                  );
                                }
                              },
                        borderRadius: BorderRadius.circular(9999),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9999),
                              gradient: LinearGradient(
                                colors: _isLoading
                                    ? [
                                        Colors.grey.shade800,
                                        Colors.grey.shade900
                                      ]
                                    : [
                                        AppTheme.primary,
                                        AppTheme.primaryContainer
                                      ],
                              ),
                              boxShadow: _isLoading
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.6),
                                        blurRadius: 48,
                                        offset: const Offset(0, 24),
                                      ),
                                    ]),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isLoading)
                                const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                )
                              else ...[
                                Text(
                                  'Start Your Journey',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: AppTheme.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward,
                                    color: AppTheme.onPrimary),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
