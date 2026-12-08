import 'dart:async';

import 'package:flutter/material.dart';

import '../core/date_helpers.dart';
import '../core/theme.dart';
import '../models/birthday.dart';
import '../services/birthday_store.dart';
import '../widgets/common_widgets.dart';
import 'add_screen.dart';

class BirthdayDetailScreen extends StatelessWidget {
  const BirthdayDetailScreen({super.key, required this.birthdayId});
  final String birthdayId;

  Future<void> _confirmDelete(BuildContext context, Birthday b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete birthday?'),
        content: Text('${b.name} will be removed from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      try {
        await store.remove(b.id).timeout(const Duration(seconds: 10));
        messenger.showSnackBar(SnackBar(content: Text('${b.name} deleted')));
      } on TimeoutException {
        messenger.showSnackBar(
          const SnackBar(
              content: Text("Deleted. It will sync when you're back online.")),
        );
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(content: Text("Couldn't delete. Please try again.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final b = store.byId(birthdayId);
        if (b == null) return const Scaffold();

        final today = dateOnly(DateTime.now());
        final days = b.daysUntil(today);
        final next = b.nextOccurrence(today);

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddBirthdayScreen(existing: b),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, b),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Center(child: Avatar(name: b.name, size: 96)),
              const SizedBox(height: 16),
              Text(
                b.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 24),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        value: days == 0 ? 'Today' : '$days',
                        label: days == 0
                            ? 'Happy birthday'
                            : (days == 1 ? 'day to go' : 'days to go'),
                      ),
                    ),
                    Container(width: 1, height: 44, color: AppColors.border),
                    Expanded(
                      child: _Stat(
                        value: formatShort(next),
                        label: weekdayNames[next.weekday - 1],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SmallLabel('Birthday'),
                    const SizedBox(height: 6),
                    Text(
                      b.dateLabel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (b.notes != null) ...[
                      const SizedBox(height: 16),
                      const SmallLabel('Notes'),
                      const SizedBox(height: 6),
                      Text(b.notes!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
