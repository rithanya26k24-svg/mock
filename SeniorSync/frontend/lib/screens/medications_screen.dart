import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  Future<void> _showAddMedicationSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    final instructionsCtrl = TextEditingController();
    String timeOfDay = 'Morning';
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    String colorHex = '#0F766E';

    const swatches = [
      '#0F766E',
      '#2563EB',
      '#D97706',
      '#7C3AED',
      '#DC2626',
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add Medication',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Medication Name',
                    hintText: 'e.g. Lisinopril',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dosageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Dosage',
                    hintText: 'e.g. 10 mg',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: timeOfDay,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Time of Day'),
                        items: const [
                          DropdownMenuItem(value: 'Morning', child: Text('Morning')),
                          DropdownMenuItem(value: 'Afternoon', child: Text('Afternoon')),
                          DropdownMenuItem(value: 'Evening', child: Text('Evening')),
                          DropdownMenuItem(value: 'Bedtime', child: Text('Bedtime')),
                        ],
                        onChanged: (v) {
                          if (v != null) setSheetState(() => timeOfDay = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                        ),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setSheetState(() => selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(selectedTime.format(ctx)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: instructionsCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Instructions (optional)',
                    hintText: 'e.g. Take with breakfast',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Label Color',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: swatches.map((hex) {
                    final active = hex == colorHex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        onTap: () => setSheetState(() => colorHex = hex),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: parseHexColor(hex),
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(
                                    color: AppColors.textPrimary, width: 3)
                                : null,
                          ),
                          child: active
                              ? const Icon(Icons.check,
                                  size: 18, color: Colors.white)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty ||
                        dosageCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final hh = selectedTime.hour.toString().padLeft(2, '0');
                    final mm = selectedTime.minute.toString().padLeft(2, '0');
                    await context.read<AppDataProvider>().addMedication(
                          name: nameCtrl.text.trim(),
                          dosage: dosageCtrl.text.trim(),
                          timeOfDay: timeOfDay,
                          scheduledTime: '$hh:$mm',
                          instructions: instructionsCtrl.text.trim(),
                          colorHex: colorHex,
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Medication'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    dosageCtrl.dispose();
    instructionsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final meds = data.medications;
    final takenCount = data.takenMedicationCount;

    const groups = ['Morning', 'Afternoon', 'Evening', 'Bedtime'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-add-med',
        onPressed: () => _showAddMedicationSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Med'),
      ),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          8,
          ResponsiveBreakpoints.horizontalPadding(context),
          96,
        ),
        children: [
          Card(
            color: AppColors.primarySurface,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: meds.isEmpty ? 0 : takenCount / meds.length,
                          strokeWidth: 7,
                          backgroundColor: AppColors.primaryLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                        Center(
                          child: Text(
                            '$takenCount/${meds.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily Adherence',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          meds.isEmpty
                              ? 'Add your first medication below.'
                              : takenCount == meds.length
                                  ? 'Great job! All medications taken today.'
                                  : '${meds.length - takenCount} remaining for today.',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (meds.isEmpty)
            EmptyStateCard(
              icon: Icons.medication_outlined,
              title: 'No medications scheduled',
              subtitle:
                  'Keep track of daily pills, dosages, and food instructions.',
              actionLabel: 'Add Medication',
              onAction: () => _showAddMedicationSheet(context),
            )
          else
            ...groups.map((group) {
              final groupMeds =
                  meds.where((m) => m.timeOfDay == group).toList();
              if (groupMeds.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        group,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                    ...groupMeds.map((med) => _MedicationTile(med: med)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _MedicationTile extends StatelessWidget {
  final MedicationItem med;

  const _MedicationTile({required this.med});

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(med.colorHex);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () =>
                    context.read<AppDataProvider>().toggleMedication(med.id),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: med.takenToday
                        ? AppColors.sageLight
                        : accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: med.takenToday ? AppColors.sage : accent,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    med.takenToday
                        ? Icons.check_rounded
                        : Icons.medication_rounded,
                    color: med.takenToday ? AppColors.sage : accent,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        decoration:
                            med.takenToday ? TextDecoration.lineThrough : null,
                        color: med.takenToday
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${med.dosage} • ${med.scheduledTime}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (med.instructions.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        med.instructions,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (val) {
                  if (val == 'toggle') {
                    context.read<AppDataProvider>().toggleMedication(med.id);
                  } else if (val == 'delete') {
                    context.read<AppDataProvider>().deleteMedication(med.id);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(med.takenToday ? 'Mark Not Taken' : 'Mark Taken'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppColors.sos)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
