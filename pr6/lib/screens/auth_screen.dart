import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../auth/auth_notifier.dart';
import '../core/api_exceptions.dart';

class LoginScreen extends StatefulWidget {
  final String? from;
  const LoginScreen({super.key, this.from});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final user = TextEditingController();
  final pass = TextEditingController();
  String? error;
  bool loading = false;
  Future<void> submit() async {
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      await context.read<AuthNotifier>().login(user.text, pass.text);
      if (mounted) context.go(widget.from ?? '/drinks');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => error = e.message);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Вход в Volt',
    subtitle: 'Каталог энергетических напитков',
    child: Form(
      key: form,
      child: Column(
        children: [
          TextFormField(
            controller: user,
            decoration: const InputDecoration(
              labelText: 'Логин или email',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Введите логин' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: pass,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Пароль',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Введите пароль' : null,
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: loading ? null : submit,
              child: Text(loading ? 'Входим…' : 'Войти'),
            ),
          ),
          TextButton(
            onPressed: () => context.go('/register'),
            child: const Text('Создать аккаунт'),
          ),
        ],
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  String? error;
  bool loading = false;
  String? validatePass(String? v) {
    if (v == null || v.length < 8) return 'Минимум 8 символов';
    if (!RegExp(r'\d').hasMatch(v) || !RegExp(r'[^A-Za-zА-Яа-я]').hasMatch(v)) {
      return 'Нужны цифра и специальный символ';
    }
    return null;
  }

  Future<void> submit() async {
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      await context.read<AuthNotifier>().register(
        name.text,
        email.text,
        pass.text,
      );
      if (mounted) context.go('/drinks');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => error = e.message);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Регистрация',
    subtitle: 'Создайте аккаунт в Volt',
    child: Form(
      key: form,
      child: Column(
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'Имя',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.length < 2 ? 'Введите имя' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: email,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || !v.contains('@')
                ? 'Введите корректный email'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: pass,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Пароль',
              border: OutlineInputBorder(),
            ),
            validator: validatePass,
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: loading ? null : submit,
              child: Text(loading ? 'Создаём…' : 'Зарегистрироваться'),
            ),
          ),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Уже есть аккаунт'),
          ),
        ],
      ),
    ),
  );
}

class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt, size: 42, color: Color(0xff12ad73)),
                  Text(
                    'VOLT',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 24),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForbiddenScreen extends StatelessWidget {
  const ForbiddenScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 60),
          const SizedBox(height: 12),
          const Text(
            'Доступ запрещён',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('Эта функция недоступна для вашей роли'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/drinks'),
            child: const Text('Вернуться в каталог'),
          ),
        ],
      ),
    ),
  );
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Панель администратора')),
    body: const Center(child: Text('Управление пользователями и ролями')),
  );
}
