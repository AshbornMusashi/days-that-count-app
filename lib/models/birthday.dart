import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/date_helpers.dart';

class Birthday {
  const Birthday({
    required this.id,
    required this.name,
    required this.day,
    required this.month,
    this.notes,
  });

  final String id;
  final String name;
  final int day;
  final int month;
  final String? notes;

  factory Birthday.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Birthday(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      day: (d['day'] as num?)?.toInt() ?? 1,
      month: (d['month'] as num?)?.toInt() ?? 1,
      notes: d['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'day': day,
        'month': month,
        if (notes != null) 'notes': notes,
      };

  // Feb 29 birthdays are celebrated on Feb 28 in non-leap years.
  DateTime _dateIn(int y) {
    if (month == 2 && day == 29 && !isLeapYear(y)) {
      return DateTime.utc(y, 2, 28);
    }
    return DateTime.utc(y, month, day);
  }

  DateTime nextOccurrence(DateTime today) {
    final t = dateOnly(today);
    var d = _dateIn(t.year);
    if (d.isBefore(t)) d = _dateIn(t.year + 1);
    return d;
  }

  int daysUntil(DateTime today) =>
      nextOccurrence(today).difference(dateOnly(today)).inDays;

  String get dateLabel => '$day ${monthNames[month - 1]}';
}
