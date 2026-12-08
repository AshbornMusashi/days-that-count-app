// Month/weekday names and small date helpers (day + month only, no birth year).

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
// February allows 29 because there is no year to check against.
const daysInMonth = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

String formatShort(DateTime d) => '${d.day} ${monthShort[d.month - 1]}';
String formatLong(DateTime d) =>
    '${weekdayNames[d.weekday - 1]}, ${d.day} ${monthNames[d.month - 1]}';

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
bool isLeapYear(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

String countdownLabel(int days) {
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  return 'In $days days';
}
