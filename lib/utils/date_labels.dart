const dayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember'
];
const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
String readableDate(DateTime date) =>
    '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
String monthLabel(DateTime date) => '${months[date.month - 1]} ${date.year}';
String shortDate(DateTime date) =>
    '${date.day} ${months[date.month - 1]} ${date.year}';
