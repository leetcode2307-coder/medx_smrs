import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const List<String> _dayLabels = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Parses an `"H:mm"` string stored in Firestore into a [TimeOfDay].
TimeOfDay? parseScheduleTime(String raw) {
  final parts = raw.trim().split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

/// Parses, deduplicates, and sorts schedule times chronologically.
List<TimeOfDay> sortedUniqueTimes(Iterable<dynamic> rawTimes) {
  final seen = <int>{};
  final parsed = <TimeOfDay>[];
  for (final item in rawTimes) {
    final tod = parseScheduleTime(item.toString());
    if (tod == null) continue;
    final minutes = tod.hour * 60 + tod.minute;
    if (seen.add(minutes)) {
      parsed.add(tod);
    }
  }
  parsed.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
  return parsed;
}

/// Formats a schedule document's frequency rule into a readable label.
String formatScheduleFrequency(Map<String, dynamic> schedule) {
  final frequencyType = (schedule['frequencyType'] ?? 'daily').toString();
  switch (frequencyType) {
    case 'specific_days':
      final rawDays = schedule['daysOfWeek'];
      if (rawDays is List && rawDays.isNotEmpty) {
        final days = rawDays
            .whereType<int>()
            .where((d) => d >= 0 && d < _dayLabels.length)
            .toSet()
            .toList()
          ..sort();
        if (days.length == 7) return 'Every day';
        if (days.isNotEmpty) {
          return days.map((d) => _dayLabels[d]).join(', ');
        }
      }
      return 'Specific days';
    case 'interval':
      final hours = schedule['intervalHours'];
      if (hours is int && hours > 0) {
        return hours == 1 ? 'Every hour' : 'Every $hours hours';
      }
      return 'Interval';
    case 'daily':
    default:
      return 'Daily';
  }
}

/// Picks the most recently created schedule map from a list of schedule maps.
Map<String, dynamic>? latestScheduleFromMaps(
  List<Map<String, dynamic>> schedules,
) {
  if (schedules.isEmpty) return null;
  final sorted = [...schedules];
  sorted.sort((a, b) {
    final aTs = a['createdAt'];
    final bTs = b['createdAt'];
    final aMs = aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
    final bMs = bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
    return bMs.compareTo(aMs);
  });
  return sorted.first;
}

({IconData icon, MaterialColor color}) _medicineStyle(String type) {
  switch (type.trim().toLowerCase()) {
    case 'capsule':
      return (icon: Icons.healing_rounded, color: Colors.purple);
    case 'syrup':
      return (icon: Icons.medication_liquid_rounded, color: Colors.teal);
    case 'injection':
      return (icon: Icons.vaccines_outlined, color: Colors.orange);
    case 'drops':
      return (icon: Icons.water_drop_outlined, color: Colors.cyan);
    case 'tablet':
    default:
      return (icon: Icons.medication_rounded, color: Colors.blue);
  }
}

/// Clean, responsive medicine card with type-aware icon badge, metadata pills,
/// and a three-dots action button that opens the timings & actions sheet.
class MedicineCard extends StatelessWidget {
  final String medicineId;
  final Map<String, dynamic> data;
  final Stream<QuerySnapshot>? schedulesStream;
  final List<Map<String, dynamic>>? schedulesOverride;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  const MedicineCard({
    super.key,
    required this.medicineId,
    required this.data,
    this.schedulesStream,
    this.schedulesOverride,
    required this.onEdit,
    required this.onDelete,
  });

  void _openOptions(BuildContext context) {
    showMedicineOptionsSheet(
      context: context,
      data: data,
      schedulesStream: schedulesStream,
      schedulesOverride: schedulesOverride,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final name = (data['name'] ?? '').toString().trim();
    final type = (data['type'] ?? 'Tablet').toString().trim();
    final dosage = (data['dosage'] ?? '').toString().trim();
    final style = _medicineStyle(type);

    final badgeBg = isDark
        ? style.color.withValues(alpha: 0.20)
        : style.color.withValues(alpha: 0.12);
    final badgeFg = isDark ? style.color.shade200 : style.color.shade700;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isDark ? colorScheme.surfaceContainer : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? colorScheme.outlineVariant.withValues(alpha: 0.85)
                : Colors.black.withValues(alpha: 0.06),
            width: 0.9,
          ),
        ),
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openOptions(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(style.icon, color: badgeFg, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Unnamed medicine' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (type.isNotEmpty)
                            _MetaPill(
                              label: type,
                              backgroundColor: badgeBg,
                              foregroundColor: badgeFg,
                            ),
                          if (dosage.isNotEmpty)
                            _MetaPill(
                              label: dosage,
                              backgroundColor: isDark
                                  ? colorScheme.surfaceContainerHigh
                                  : Colors.grey.shade100,
                              foregroundColor: colorScheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Timings & options',
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => _openOptions(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _MetaPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: foregroundColor,
          height: 1.15,
        ),
      ),
    );
  }
}

/// Opens a rounded bottom sheet showing the medicine's reminder timings plus
/// Edit and Delete actions.
Future<void> showMedicineOptionsSheet({
  required BuildContext context,
  required Map<String, dynamic> data,
  Stream<QuerySnapshot>? schedulesStream,
  List<Map<String, dynamic>>? schedulesOverride,
  required VoidCallback onEdit,
  required Future<void> Function() onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _MedicineOptionsSheet(
      data: data,
      schedulesStream: schedulesStream,
      schedulesOverride: schedulesOverride,
      onEdit: () {
        Navigator.of(sheetContext).pop();
        onEdit();
      },
      onDelete: () async {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(sheetContext).pop();
        try {
          await onDelete();
        } catch (e) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Failed to delete medicine. Please try again.'),
            ),
          );
        }
      },
    ),
  );
}

class _MedicineOptionsSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final Stream<QuerySnapshot>? schedulesStream;
  final List<Map<String, dynamic>>? schedulesOverride;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  const _MedicineOptionsSheet({
    required this.data,
    this.schedulesStream,
    this.schedulesOverride,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final name = (data['name'] ?? '').toString().trim();
    final type = (data['type'] ?? 'Tablet').toString().trim();
    final dosage = (data['dosage'] ?? '').toString().trim();
    final style = _medicineStyle(type);

    final badgeBg = isDark
        ? style.color.withValues(alpha: 0.20)
        : style.color.withValues(alpha: 0.12);
    final badgeFg = isDark ? style.color.shade200 : style.color.shade700;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? colorScheme.surfaceContainerLow
                  : colorScheme.surfaceContainerLowest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: isDark
                  ? Border(
                      top: BorderSide(
                        color: colorScheme.outlineVariant,
                        width: 0.8,
                      ),
                    )
                  : null,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(style.icon, color: badgeFg, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Unnamed medicine' : name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              dosage.isEmpty ? type : '$type • $dosage',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        icon: Icon(
                          Icons.close_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Timings section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colorScheme.surfaceContainer
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: isDark ? 0.9 : 0.65,
                        ),
                      ),
                    ),
                    child: _buildTimingsContent(context),
                  ),

                  const SizedBox(height: 14),
                  _ActionTile(
                    icon: Icons.edit_outlined,
                    label: 'Edit medicine',
                    color: colorScheme.onSurface,
                    onTap: onEdit,
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.delete_outline_rounded,
                    label: 'Delete medicine',
                    color: colorScheme.error,
                    onTap: onDelete,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimingsContent(BuildContext context) {
    final override = schedulesOverride;
    if (override != null) {
      return _TimingsBody(schedules: override);
    }
    final stream = schedulesStream;
    if (stream == null) {
      return const _TimingsBody(schedules: []);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Text(
            'Could not load reminder timings.',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          );
        }

        final docs = snapshot.data?.docs ?? const [];
        final maps = docs
            .map((d) => d.data() as Map<String, dynamic>? ?? const {})
            .toList();
        return _TimingsBody(schedules: maps);
      },
    );
  }
}

class _TimingsBody extends StatelessWidget {
  final List<Map<String, dynamic>> schedules;

  const _TimingsBody({required this.schedules});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final latest = latestScheduleFromMaps(schedules);
    if (latest == null) {
      return Row(
        children: [
          Icon(
            Icons.schedule_outlined,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            'No timings added yet',
            style: TextStyle(
              fontSize: 13.5,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    final frequency = formatScheduleFrequency(latest);
    final reminderEnabled = latest['reminderEnabled'] != false;
    final rawTimes = latest['times'];
    final times = rawTimes is List ? sortedUniqueTimes(rawTimes) : <TimeOfDay>[];

    final statusColor = reminderEnabled
        ? (isDark ? Colors.green.shade300 : Colors.green.shade700)
        : colorScheme.onSurfaceVariant;
    final statusBg = reminderEnabled
        ? (isDark
            ? Colors.green.withValues(alpha: 0.16)
            : Colors.green.withValues(alpha: 0.10))
        : (isDark ? colorScheme.surfaceContainerHigh : Colors.grey.shade100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Reminder timings',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                reminderEnabled ? 'On' : 'Off',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          frequency,
          style: TextStyle(
            fontSize: 12.5,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (times.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final time in times)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(
                      alpha: isDark ? 0.65 : 0.55,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.alarm_rounded,
                        size: 14,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        time.format(context),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ] else if ((latest['frequencyType'] ?? '') != 'interval') ...[
          const SizedBox(height: 8),
          Text(
            'No specific times set',
            style: TextStyle(
              fontSize: 12.5,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Material(
      color: isDark ? colorScheme.surfaceContainer : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.9 : 0.65,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
