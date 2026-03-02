/// Нормализация номера телефона (документация API: 7XXXXXXXXXX)
String normalizePhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return phone;
  if (digits.length == 10 && digits.startsWith('7')) {
    return '7$digits';
  }
  if (digits.length == 11 && digits.startsWith('8')) {
    return '7${digits.substring(1)}';
  }
  return digits.startsWith('7') ? digits : '7$digits';
}
