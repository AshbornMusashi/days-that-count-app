import 'package:flutter/material.dart';

import '../core/date_helpers.dart';
import '../core/theme.dart';
import '../models/birthday.dart';
import '../services/birthday_store.dart';
import '../widgets/birthday_tile.dart';
import '../widgets/common_widgets.dart';

// HOME: next birthday + search + everyone grouped by month

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onAdd});
  final VoidCallback onAdd;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<Widget> _monthGroups(List<Birthday> list, DateTime today) {
    final widgets = <Widget>[];
    String? lastKey;
    for (final b in list) {
      final next = b.nextOccurrence(today);
      final key = '${next.year}-${next.month}';
      if (key != lastKey) {
        lastKey = key;
        final month = monthNames[next.month - 1];
        final label = next.year == today.year ? month : '$month ${next.year}';
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 22, bottom: 10),
            child: SmallLabel(label),
          ),
        );
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: BirthdayTile(birthday: b, today: today),
        ),
      );
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: store,
          builder: (context, _) {
            if (store.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (store.error != null) {
              return EmptyState(
                icon: Icons.cloud_off_rounded,
                title: "Couldn't load birthdays",
                message: store.error!,
                actionLabel: 'Try again',
                onAction: store.retry,
              );
            }
            if (store.all.isEmpty) {
              return EmptyState(
                icon: Icons.cake_outlined,
                title: 'No birthdays yet',
                message: 'Add your first birthday so you never forget.',
                actionLabel: 'Add a birthday',
                onAction: widget.onAdd,
              );
            }

            final today = dateOnly(DateTime.now());
            final sorted = store.sortedUpcoming();
            final searching = _query.isNotEmpty;
            final matches = sorted
                .where((b) => b.name.toLowerCase().contains(_query))
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatLong(DateTime.now()),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onAdd,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.add_rounded, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Search birthdays',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searching
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                if (!searching) ...[
                  const SizedBox(height: 16),
                  NextBirthdayCard(birthday: sorted.first, today: today),
                  const SizedBox(height: 28),
                  const SmallLabel('Everyone'),
                  const SizedBox(height: 12),
                ] else
                  const SizedBox(height: 20),
                if (matches.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text(
                        'No matches',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ..._monthGroups(matches, today),
              ],
            );
          },
        ),
      ),
    );
  }
}

class NextBirthdayCard extends StatelessWidget {
  const NextBirthdayCard({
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

    final bg = isToday ? AppColors.highlight : AppColors.primary;
    final fg = isToday ? AppColors.ink : Colors.white;
    final muted = isToday ? const Color(0xB315191C) : const Color(0xB3FFFFFF);
    final accent = isToday ? AppColors.ink : AppColors.highlight;

    return GestureDetector(
      onTap: () => openDetail(context, birthday),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SmallLabel(
                  isToday ? 'Today' : 'Next birthday',
                  color: accent,
                ),
                const Spacer(),
                Text(
                  formatShort(next),
                  style: TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              birthday.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 20),
            if (isToday)
              Text(
                'Send your wishes today.',
                style: TextStyle(color: muted, fontSize: 15),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$days',
                    style: TextStyle(
                      color: accent,
                      fontSize: 60,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2,
                      height: 0.9,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      days == 1 ? 'day to go' : 'days to go',
                      style: TextStyle(color: muted, fontSize: 15),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
