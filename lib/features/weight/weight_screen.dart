import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/weight_log.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class WeightScreen extends ConsumerWidget {
  const WeightScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weightsAsync = ref.watch(weightsProvider(petId));

    return AppScaffold(
      title: 'Weight tracker',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _logWeight(context, ref),
        child: const Icon(Icons.add),
      ),
      body: weightsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (logs) {
          if (logs.isEmpty) {
            return const EmptyState(
              icon: Icons.monitor_weight,
              title: 'No weight logs',
              subtitle: 'Track weight over time to monitor health trends.',
            );
          }

          return Column(
            children: [
              SizedBox(
                height: 220,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: logs.asMap().entries.map((e) {
                            return FlSpot(e.key.toDouble(), e.value.weightValue);
                          }).toList(),
                          isCurved: true,
                          color: AppColors.forestGreen,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.forestGreen.withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (_, i) {
                    final log = logs[logs.length - 1 - i];
                    return RecordCard(
                      title: '${log.weightValue} ${log.unit}',
                      subtitle: DateFormat.yMMMd().format(log.date),
                      onTap: () => _logWeight(context, ref, existing: log),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _logWeight(
    BuildContext context,
    WidgetRef ref, {
    WeightLog? existing,
  }) async {
    final weightCtrl = TextEditingController(
      text: existing?.weightValue.toString() ?? '',
    );
    DateTime date = existing?.date ?? DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(existing == null ? 'Log weight' : 'Edit weight',
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: weightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)', suffixText: 'kg'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(DateFormat.yMMMd().format(date)),
              onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (d != null) date = d;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final weight = double.tryParse(weightCtrl.text.trim());
                if (weight == null) return;
                final log = WeightLog(
                  id: existing?.id ?? const Uuid().v4(),
                  petId: petId,
                  date: date,
                  weightValue: weight,
                );
                await ref.read(weightRepositoryProvider).save(log);
                final pet = await ref.read(petRepositoryProvider).getById(petId);
                if (pet != null) {
                  await ref.read(petRepositoryProvider).save(
                        pet.copyWith(weightCurrent: weight),
                      );
                }
                ref.invalidate(weightsProvider(petId));
                ref.invalidate(petsProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
