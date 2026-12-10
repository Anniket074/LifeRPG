import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';
import '../../services/notification_service.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _nameController = TextEditingController(text: userProvider.user?.name ?? '');
    _emailController = TextEditingController(text: userProvider.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile(UserProvider provider) {
    if (_formKey.currentState!.validate()) {
      provider.updateProfile(_nameController.text, _emailController.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully!'),
          backgroundColor: AppTheme.primary,
        ),
      );
    }
  }

  Future<void> _updateNotifications(
      UserProvider provider, bool enabled, bool taskReminders, TimeOfDay time) async {
    await provider.updateNotificationSettings(enabled, taskReminders, time);
    
    if (enabled && taskReminders) {
      final granted = await NotificationService.instance.requestPermissions();
      if (granted) {
        await NotificationService.instance.scheduleDailyReminder(time);
      } else {
        // Permission denied, revert or inform user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notification permissions denied.')),
          );
        }
      }
    } else {
      await NotificationService.instance.cancelAllNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Settings',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              _buildSectionHeader(context, 'Profile'),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextField(
                      controller: _nameController,
                      label: 'Name',
                      icon: Icons.person,
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(value.trim())) {
                            return 'Enter a valid email';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _saveProfile(userProvider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              _buildSectionHeader(context, 'Notifications'),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      activeColor: AppTheme.primary,
                      title: const Text('Enable Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text('Master switch for all alerts', style: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 12)),
                      value: userProvider.notificationsEnabled,
                      onChanged: (val) {
                        _updateNotifications(userProvider, val, userProvider.taskReminders, userProvider.reminderTime);
                      },
                    ),
                    if (userProvider.notificationsEnabled) ...[
                      const Divider(color: AppTheme.surfaceContainerHigh, height: 1),
                      SwitchListTile(
                        activeColor: AppTheme.primary,
                        title: const Text('Task Reminders', style: TextStyle(color: Colors.white)),
                        value: userProvider.taskReminders,
                        onChanged: (val) {
                          _updateNotifications(userProvider, true, val, userProvider.reminderTime);
                        },
                      ),
                      ListTile(
                        enabled: userProvider.taskReminders,
                        title: const Text('Daily Reminder Time', style: TextStyle(color: Colors.white)),
                        subtitle: Text(userProvider.reminderTime.format(context), style: TextStyle(color: AppTheme.primary)),
                        trailing: const Icon(Icons.access_time, color: AppTheme.outline),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: userProvider.reminderTime,
                          );
                          if (time != null) {
                            _updateNotifications(userProvider, true, userProvider.taskReminders, time);
                          }
                        },
                      ),
                    ]
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              _buildSectionHeader(context, 'AI Configuration'),
              Builder(
                builder: (context) {
                  final hasKey = userProvider.geminiApiKey != null && userProvider.geminiApiKey!.isNotEmpty;
                  return _buildSettingsTile(
                    context,
                    icon: Icons.auto_awesome,
                    title: 'Gemini API Key',
                    subtitle: hasKey ? 'Key configured' : 'Configure key to enable AI tasks',
                    onTapOverride: () => _showApiKeyDialog(context, userProvider),
                  );
                }
              ),
              const SizedBox(height: 32),
              
              _buildSectionHeader(context, 'About'),
              _buildSettingsTile(context,
                  icon: Icons.info, title: 'App Version', subtitle: '1.0.0 (Beta)'),
              _buildSettingsTile(context,
                  icon: Icons.description,
                  title: 'Terms of Service',
                  subtitle: 'Read our terms and conditions',
                  onTapOverride: () {}), // No-op for now

              const SizedBox(height: 32),

              _buildSectionHeader(context, 'Danger Zone'),
              Container(
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  ),
                  title: const Text(
                    'Reset App Data',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Erase all data and start fresh',
                    style: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.redAccent),
                  onTap: () => _showResetConfirmation(context, userProvider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppTheme.onSurfaceVariant),
        prefixIcon: Icon(icon, color: AppTheme.primary),
        filled: true,
        fillColor: AppTheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, left: 8.0),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.primary,
              letterSpacing: 2.0,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context,
      {required IconData icon,
      required String title,
      required String subtitle,
      VoidCallback? onTapOverride}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary),
        ),
        title: Text(
          title,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.outline),
        onTap: onTapOverride,
      ),
    );
  }

  void _showApiKeyDialog(BuildContext context, UserProvider provider) {
    final controller = TextEditingController(text: provider.geminiApiKey ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceContainerHigh,
          title: const Text('Gemini API Key', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter your API key',
              hintStyle: TextStyle(color: AppTheme.onSurfaceVariant),
              filled: true,
              fillColor: AppTheme.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.onSurfaceVariant)),
            ),
            TextButton(
              onPressed: () {
                provider.saveGeminiApiKey(controller.text);
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showResetConfirmation(BuildContext context, UserProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceContainerHigh,
          title: const Text('Reset All Data?', style: TextStyle(color: Colors.white)),
          content: const Text(
            'This will permanently erase all your progress, tasks, settings, and return you to the welcome screen. This action cannot be undone.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.onSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx); // Close dialog
                await provider.resetApp();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                    (route) => false,
                  );
                }
              },
              child: const Text('Reset Everything',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
