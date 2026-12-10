import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/user_provider.dart';
import '../../data/database_helper.dart';

class FocusDashboardScreen extends StatefulWidget {
  const FocusDashboardScreen({Key? key}) : super(key: key);

  @override
  State<FocusDashboardScreen> createState() => _FocusDashboardScreenState();
}

class _FocusDashboardScreenState extends State<FocusDashboardScreen>
    with SingleTickerProviderStateMixin {
  int _completedTasks = 0;
  int _totalFocusMinutes = 0;
  int _currentXp = 0;
  int _userLevel = 1;
  int _xpForNextLevel = 100;
  bool _isLoading = true;

  late AnimationController _animController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _loadAnalytics();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadAnalytics() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user == null || user.id == null) {
      setState(() => _isLoading = false);
      return;
    }
    final db = DatabaseHelper.instance;
    final completed = await db.getCompletedTaskCount(user.id!);
    final focusMins = await db.getTotalFocusMinutes(user.id!);

    if (mounted) {
      setState(() {
        _completedTasks = completed;
        _totalFocusMinutes = focusMins;
        // Use the authoritative XP from the User model, not from UserTasks sum
        _currentXp = user.currentXp;
        _userLevel = user.level;
        _xpForNextLevel = AppConstants.xpRequiredForLevel(user.level);
        _isLoading = false;
      });
      _animController.forward();
    }
  }

  String _formatDuration(int totalMinutes) {
    if (totalMinutes < 60) return '${totalMinutes}m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary))
            : RefreshIndicator(
                color: AppTheme.primary,
                backgroundColor: AppTheme.surfaceContainerHigh,
                onRefresh: _loadAnalytics,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: _fadeIn,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primary,
                                    AppTheme.primary.withOpacity(0.6),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.3),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.timer,
                                  size: 28, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Focus Dashboard',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Your productivity at a glance',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: AppTheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Main stats row
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.check_circle_rounded,
                                iconColor: const Color(0xFF4CAF50),
                                label: 'Tasks Done',
                                value: '$_completedTasks',
                                gradientColors: [
                                  const Color(0xFF4CAF50).withOpacity(0.15),
                                  const Color(0xFF4CAF50).withOpacity(0.05),
                                ],
                                borderColor:
                                    const Color(0xFF4CAF50).withOpacity(0.2),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.local_fire_department_rounded,
                                iconColor: const Color(0xFFFF9800),
                                label: 'Focus Time',
                                value: _formatDuration(_totalFocusMinutes),
                                gradientColors: [
                                  const Color(0xFFFF9800).withOpacity(0.15),
                                  const Color(0xFFFF9800).withOpacity(0.05),
                                ],
                                borderColor:
                                    const Color(0xFFFF9800).withOpacity(0.2),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Current XP card — shows actual XP from user profile
                        _StatCard(
                          icon: Icons.auto_awesome,
                          iconColor: AppTheme.primary,
                          label: 'Current XP  (Level $_userLevel)',
                          value: '$_currentXp / $_xpForNextLevel XP',
                          gradientColors: [
                            AppTheme.primary.withOpacity(0.15),
                            AppTheme.primary.withOpacity(0.05),
                          ],
                          borderColor: AppTheme.primary.withOpacity(0.2),
                        ),

                        const SizedBox(height: 32),

                        // Focus breakdown
                        _buildBreakdownSection(context),

                        const SizedBox(height: 32),

                        // How to use focus mode
                        _buildHowToCard(context),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBreakdownSection(BuildContext context) {
    final avgMinutes = _completedTasks > 0
        ? (_totalFocusMinutes / _completedTasks).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BREAKDOWN',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.primary,
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          _BreakdownRow(
            label: 'Avg Focus per Task',
            value: _formatDuration(avgMinutes),
            icon: Icons.schedule,
          ),
          const SizedBox(height: 16),
          _BreakdownRow(
            label: 'Completed Sessions',
            value: '$_completedTasks',
            icon: Icons.repeat,
          ),
          const SizedBox(height: 16),
          _BreakdownRow(
            label: 'Total Deep Work',
            value: _formatDuration(_totalFocusMinutes),
            icon: Icons.psychology,
          ),
        ],
      ),
    );
  }

  Widget _buildHowToCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lightbulb_outline,
                    color: AppTheme.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                'How to Record Focus Time',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStep(context, '1', 'Go to the Task List tab'),
          const SizedBox(height: 8),
          _buildStep(context, '2', 'Tap on any quest to open the Focus Timer'),
          const SizedBox(height: 8),
          _buildStep(context, '3', 'Press Play to start the countdown timer'),
          const SizedBox(height: 8),
          _buildStep(context, '4',
              'Focus until done, then tap End Quest to record time & earn XP'),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final List<Color> gradientColors;
  final Color borderColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.gradientColors,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.onSurfaceVariant, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
