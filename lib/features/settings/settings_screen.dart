import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsEnabledProvider);
    final cloudBackup = ref.watch(cloudBackupEnabledProvider);

    return AppScaffold(
      title: 'Settings',
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Reminders & notifications'),
            subtitle: const Text('Vaccination and medication alerts'),
            value: notifications,
            onChanged: (v) => ref.read(notificationsEnabledProvider.notifier).set(v),
          ),
          SwitchListTile(
            title: const Text('Cloud backup'),
            subtitle: Text(
              AppConfig.isSupabaseConfigured
                  ? 'Sync records to Supabase when signed in'
                  : 'Configure SUPABASE_URL in .env to enable',
            ),
            value: cloudBackup && AppConfig.isSupabaseConfigured,
            onChanged: AppConfig.isSupabaseConfigured
                ? (v) => ref.read(cloudBackupEnabledProvider.notifier).set(v)
                : null,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cloud_done),
            title: const Text('Backup status'),
            subtitle: Text(
              AppConfig.isSupabaseConfigured
                  ? (cloudBackup ? 'Cloud sync enabled' : 'Local only')
                  : 'Local storage active · Cloud not configured',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.document_scanner),
            title: const Text('Scan service'),
            subtitle: Text(
              AppConfig.isGeminiConfigured
                  ? 'Gemini API connected'
                  : 'Add GEMINI_API_KEY to .env for scan-to-fill',
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy'),
            subtitle: const Text(
              'Scans are read by an AI service to save you typing. '
              'You can skip scanning and enter details manually.',
            ),
            isThreeLine: true,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/auth');
            },
          ),
        ],
      ),
    );
  }
}
