String? requiredText(String? value, {String label = 'Поле'}) =>
    value == null || value.trim().isEmpty ? '$label обязательно' : null;
String? limitedText(
  String? value, {
  required String label,
  int min = 2,
  int max = 80,
}) {
  final required = requiredText(value, label: label);
  if (required != null) return required;
  if (value!.trim().length < min) return '$label: минимум $min символа';
  if (value.trim().length > max) return '$label: максимум $max символов';
  return null;
}

String? positiveNumber(
  String? value, {
  required String label,
  int max = 10000,
}) {
  final n = int.tryParse(value ?? '');
  if (n == null || n <= 0) return '$label должно быть положительным числом';
  if (n > max) return '$label не может быть больше $max';
  return null;
}
