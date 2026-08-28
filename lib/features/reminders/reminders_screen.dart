import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/reminder_item.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersProvider);
    final dateFmt = DateFormat.yMMMd();

    return AppScaffold(
      title: 'Reminders',
      body: remindersAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(remindersProvider),
        ),
        data: (reminders) {
          if (reminders.isEmpty) {
            return const EmptyState(
              icon: Icons.event_available,
              title: 'All caught up',
              subtitle: 'No upcoming vaccinations or medication reminders.',
            );
          }

          return ListView.builder(
            itemCount: reminders.length,
            itemBuilder: (_, i) {
              final r = reminders[i];
              final color = r.isOverdue
                  ? Colors.red.shade100
                  : r.isDueSoon
                      ? AppColors.terracottaLight.withOpacity(0.3)
                      : null;

              final icon = switch (r.sourceType) {
                ReminderSourceType.vaccine => Icons.vaccines,
                ReminderSourceType.medication => Icons.medication,
                ReminderSourceType.visit => Icons.local_hospital,
              };

              return Card(
                color: color,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: Icon(icon, color: AppColors.terracotta),
                  title: Text(r.title),
                  subtitle: Text('${r.petName}${r.subtitle != null ? ' · ${r.subtitle}' : ''}'),
                  trailing: Text(
                    dateFmt.format(r.dueDate),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: r.isOverdue ? Colors.red : AppColors.charcoal,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
