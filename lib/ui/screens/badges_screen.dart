import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

// Career-specific badge names (levels 1-20)
const Map<String, List<String>> careerBadgeNames = {
  'Game Developer': [
    'Toddler',
    'Novice',
    'Apprentice',
    'Adept',
    'Journeyman',
    'Expert',
    'Master',
    'Grandmaster',
    'Legend',
    'Mythic',
    'Titan',
    'Champion',
    'Conqueror',
    'Overlord',
    'Sage',
    'Virtuoso',
    'Prodigy',
    'Strategist',
    'Architect',
    'Visionary',
  ],
  'Fitness': [
    'Couch Potato',
    'Warm-Up Warrior',
    'Gym Rookie',
    'Rep Counter',
    'Sweat Starter',
    'Iron Pumper',
    'Trail Blazer',
    'Endurance Engine',
    'Muscle Machine',
    'Peak Performer',
    'Beast Mode',
    'Iron Will',
    'Titan Lifter',
    'Marathon Master',
    'Steel Warrior',
    'Power Surge',
    'Olympian',
    'Spartan Elite',
    'Apex Predator',
    'Living Legend',
  ],
  'Student': [
    'Daydreamer',
    'Page Turner',
    'Note Taker',
    'Quiz Whiz',
    'Bookworm',
    'Honor Roll',
    'Study Guru',
    'Lab Ace',
    'Dean\'s List',
    'Knowledge Seeker',
    'Scholar',
    'Thesis Crafter',
    'Research Pro',
    'Academic Star',
    'Magna Cum Laude',
    'Summa Cum Laude',
    'Valedictorian',
    'Thought Leader',
    'Mastermind',
    'Polymath',
  ],
  'Freelancer': [
    'Side Hustler',
    'Gig Finder',
    'Invoice Sender',
    'Client Charmer',
    'Solo Operator',
    'Deadline Crusher',
    'Portfolio Builder',
    'Niche Expert',
    'Repeat Client',
    'Revenue Stream',
    'Brand Builder',
    'Agency of One',
    'Market Mover',
    'Industry Voice',
    'Thought Leader',
    'Mentor',
    'Empire Builder',
    'Rainmaker',
    'Mogul',
    'Tycoon',
  ],
};

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Achievements & Badges',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.1),
                      blurRadius: 40,
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppTheme.tertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.workspace_premium,
                          color: AppTheme.onTertiaryContainer, size: 36),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Master Achiever',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your current top title.',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 0.8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // Dynamic badges based on user level and career
                  // Fetch user data
                  final userProvider = Provider.of<UserProvider>(context);
                  final user = userProvider.user;
                  final currentLevel = user?.level ?? 1;
                  final careerTitle = userProvider.careerTitle;
                  // Determine if this badge is unlocked (level >= badgeLevel)
                  final badgeLevel = index + 1; // Levels 1..20
                  final isUnlocked = currentLevel >= badgeLevel;
                  // Badge name depends on career and level
final badgeList = careerBadgeNames[careerTitle] ?? List.generate(20, (i) => 'Level ${i + 1}');
final badgeName = isUnlocked ? badgeList[badgeLevel - 1] : 'Locked';
                  // badgeName defined using careerBadgeNames above
                  return Container(
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppTheme.surfaceContainerLow
                          : AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isUnlocked
                            ? AppTheme.outlineVariant.withOpacity(0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isUnlocked ? Icons.shield : Icons.lock,
                          color: isUnlocked
                              ? AppTheme.primary
                              : AppTheme.onSurfaceVariant.withOpacity(0.5),
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          badgeName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isUnlocked ? Colors.white : AppTheme.onSurfaceVariant,
                            fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                childCount: 20, // 20 badges for levels 1-20
              ),
            ),
          ),
        ],
      ),
    );
  }
}
