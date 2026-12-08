import 'package:flutter/material.dart';

import '../core/date_helpers.dart';
import '../core/theme.dart';
import '../models/birthday.dart';
import '../screens/detail_screen.dart';
import 'common_widgets.dart';

void openDetail(BuildContext context, Birthday b) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => BirthdayDetailScreen(birthdayId: b.id)),
  );
}

class BirthdayTile extends StatelessWidget {
  const BirthdayTile({
    super.key,
    required this.birthday,
    required this.today,
  });

  final Birthday birthday;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final days = birthday.daysUntil(today);
    final isToday = days == 0;
    final next = birthday.nextOccurrence(today);
    final subtitle = '${weekdayNames[next.weekday - 1]}, ${formatShort(next)}';

    return AppCard(
      onTap: () => openDetail(context, birthday),
      color: isToday ? AppColors.primary : AppColors.surface,
      borderColor: isToday ? AppColors.primary : AppColors.border,
      child: Row(
        children: [
          Avatar(name: birthday.name),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  birthday.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isToday ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isToday
                        ? const Color(0xB3FFFFFF)
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CountdownPill(days: days, isToday: isToday),
        ],
      ),
    );
  }
}
