import 'package:flutter_test/flutter_test.dart';
import 'package:pr6/auth/auth_models.dart';
import 'package:pr6/models/catalog_models.dart';
import 'package:pr6/validation/validators.dart';

void main() {
  test(
    'обязательное поле отклоняет пустую строку',
    () => expect(requiredText(''), isNotNull),
  );
  test(
    'обязательное поле принимает текст',
    () => expect(requiredText('Volt'), isNull),
  );
  test(
    'ограниченный текст проверяет минимум',
    () => expect(limitedText('A', label: 'Название'), isNotNull),
  );
  test(
    'ограниченный текст принимает нормальное значение',
    () => expect(limitedText('Volt Energy', label: 'Название'), isNull),
  );
  test(
    'число должно быть положительным',
    () => expect(positiveNumber('0', label: 'Цена'), isNotNull),
  );
  test(
    'число не должно превышать лимит',
    () => expect(positiveNumber('11', label: 'Цена', max: 10), isNotNull),
  );
  test(
    'числовой валидатор принимает значение',
    () => expect(positiveNumber('250', label: 'Кофеин'), isNull),
  );
  test('модель напитка безопасно разбирает пустой ответ', () {
    final drink = EnergyDrink.fromJson({});
    expect(drink.name, isEmpty);
    expect(drink.caffeine, 0);
  });
  test('модель пользователя разбирает роль администратора', () {
    final user = AppUser.fromJson({'id': 1, 'name': 'A', 'role': 'ADMIN'});
    expect(user.role, Role.admin);
  });
  test('модель пользователя использует роль покупателя по умолчанию', () {
    expect(AppUser.fromJson({}).role, Role.reader);
  });
}
