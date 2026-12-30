import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  String _selectedType = 'heart_rate';

  static const _types = [
    ('heart_rate', 'Heart Rate', Icons.favorite_rounded, AppColors.sos),
    ('blood_pressure', 'Blood Pressure', Icons.monitor_heart_rounded, AppColors.primary),
    ('blood_glucose', 'Blood Sugar', Icons.water_drop_rounded, AppColors.blue),
    ('weight', 'Weight', Icons.scale_rounded, AppColors.violet),
  ];

  Color _colorForType(String type) {
    return _types.firstWhere((e) => e.$1 == type, orElse: () => _types.first).$4;
  }

  Future<void> _showLogVitalSheet(BuildContext context) async {
    String type = _selectedType;
    final valCtrl = TextEditingController();
    final secCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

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
                  'Log Health Reading',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Reading Type'),
                  items: _types
                      .map((t) => DropdownMenuItem(
                            value: t.$1,
                            child: Text(t.$2),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => type = v);
                  },
                ),
                const SizedBox(height: 12),
                if (type == 'blood_pressure')
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: valCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Systolic (top)',
                            hintText: '120',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: secCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Diastolic (bottom)',
                            hintText: '80',
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  TextField(
                    controller: valCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                          'Value (${VitalReading.defaultUnitForType(type)})',
                      hintText: type == 'heart_rate'
                          ? '72'
                          : type == 'blood_glucose'
                              ? '110'
                              : '64.5',
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'e.g. Resting morning check',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final primary = double.tryParse(valCtrl.text.trim());
                    final secondary = secCtrl.text.trim().isNotEmpty
                        ? double.tryParse(secCtrl.text.trim())
                        : null;
                    if (primary == null) return;
                    if (type == 'blood_pressure' && secondary == null) return;

                    await context.read<AppDataProvider>().addVital(
                          type: type,
                          value: primary,
                          secondaryValue: secondary,
                          notes: notesCtrl.text.trim(),
                        );
                    if (mounted) {
                      setState(() => _selectedType = type);
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Reading'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    valCtrl.dispose();
    secCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final readingsAsc = data.vitalsForType(_selectedType);
    final readingsDesc = readingsAsc.reversed.toList();
    final accent = _colorForType(_selectedType);

    return Scaffold(
      appBar: AppBar(title: const Text('Health Vitals')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-log-vital',
        onPressed: () => _showLogVitalSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Reading'),
      ),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          6,
          ResponsiveBreakpoints.horizontalPadding(context),
          96,
        ),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _types.map((t) {
                final selected = t.$1 == _selectedType;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedType = t.$1),
                    avatar: Icon(
                      t.$3,
                      size: 18,
                      color: selected ? t.$4 : AppColors.textSecondary,
                    ),
                    label: Text(t.$2),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Latest reading summary + trend chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              VitalReading.labelForType(_selectedType),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    readingsDesc.isNotEmpty
                                        ? readingsDesc.first.displayValue
                                        : '--',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  VitalReading.defaultUnitForType(_selectedType),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (readingsDesc.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: readingsDesc.first.status == 'normal'
                              ? 'Normal'
                              : 'Check-In',
                          color: readingsDesc.first.status == 'normal'
                              ? AppColors.sage
                              : AppColors.amber,
                          backgroundColor: readingsDesc.first.status == 'normal'
                              ? AppColors.sageLight
                              : AppColors.amberLight,
                          icon: readingsDesc.first.status == 'normal'
                              ? Icons.check_circle_rounded
                              : Icons.info_rounded,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (readingsAsc.length >= 2)
                    SizedBox(
                      height: 190,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) => const FlLine(
                              color: AppColors.border,
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (val, _) => Text(
                                  val.toInt().toString(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (val, _) {
                                  final idx = val.toInt();
                                  if (idx < 0 || idx >= readingsAsc.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      DateFormat('M/d')
                                          .format(readingsAsc[idx].recordedAt),
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              isCurved: true,
                              color: accent,
                              barWidth: 3.5,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, bar, idx) =>
                                    FlDotCirclePainter(
                                  radius: 4.5,
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                  strokeColor: accent,
                                ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: accent.withValues(alpha: 0.12),
                              ),
                              spots: [
                                for (var i = 0; i < readingsAsc.length; i++)
                                  FlSpot(i.toDouble(), readingsAsc[i].value),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Log at least 2 readings to see your trend chart.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Recent History', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (readingsDesc.isEmpty)
            EmptyStateCard(
              icon: Icons.monitor_heart_outlined,
              title: 'No readings yet',
              subtitle: 'Tap Log Reading to record your first measurement.',
              actionLabel: 'Log Reading',
              onAction: () => _showLogVitalSheet(context),
            )
          else
            ...readingsDesc.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: accent.withValues(alpha: 0.14),
                      child: Icon(
                        Icons.show_chart_rounded,
                        color: accent,
                      ),
                    ),
                    title: Text(
                      '${r.displayValue} ${r.unit}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    subtitle: Text(
                      '${DateFormat('MMM d, h:mm a').format(r.recordedAt)}${r.notes.isNotEmpty ? ' • ${r.notes}' : ''}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.textMuted),
                      onPressed: () =>
                          context.read<AppDataProvider>().deleteVital(r.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
