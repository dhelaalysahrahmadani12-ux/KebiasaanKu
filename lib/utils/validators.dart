String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
    return 'Masukkan email yang valid';
  }
  return null;
}

String? validatePassword(String? value) =>
    value == null || value.length < 6 ? 'Minimal 6 karakter' : null;
String? validateHabitName(String? value) =>
    value == null || value.trim().isEmpty ? 'Nama kebiasaan wajib diisi' : null;
