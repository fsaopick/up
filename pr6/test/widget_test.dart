import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pr6/screens/auth_screen.dart';
import 'package:pr6/auth/auth_api.dart';
import 'package:pr6/auth/auth_notifier.dart';
import 'package:pr6/auth/token_store.dart';
import 'package:pr6/widgets/catalog_states.dart';
import 'package:pr6/widgets/role_action.dart';

void main() {
  testWidgets('auth layout renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AuthLayout(title: 'Вход', subtitle: 'Volt', child: Text('Форма')),
      ),
    );
    expect(find.text('VOLT'), findsOneWidget);
    expect(find.text('Форма'), findsOneWidget);
  });

  testWidgets('показывается состояние загрузки', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogLoading()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('показывается пустой результат', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogEmpty()));
    expect(find.text('Ничего не найдено'), findsOneWidget);
  });

  testWidgets('ошибка содержит кнопку повтора', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogError(
          message: 'Сервер недоступен',
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Повторить'));
    expect(retried, isTrue);
  });

  testWidgets('пустая форма входа показывает валидацию', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthNotifier(prefs, AuthApi(Dio()), TokenStore());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.tap(find.text('Войти'));
    await tester.pump();
    expect(find.text('Введите логин'), findsOneWidget);
  });

  testWidgets('недоступное действие скрыто для роли', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoleAction(allowed: false, child: Text('Добавить')),
      ),
    );
    expect(find.text('Добавить'), findsNothing);
  });
}
