import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api_client.dart';
import 'repositories/api_repository.dart';
import 'state/catalog_notifier.dart';
import 'router.dart';
import 'auth/auth_api.dart';
import 'auth/auth_notifier.dart';
import 'auth/token_store.dart';
import 'auth/inactivity_watcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _start();
}

Future<void> _start() async {
  final prefs = await SharedPreferences.getInstance();
  final tokens = TokenStore();
  final dio = buildDio(tokens);
  final auth = AuthNotifier(prefs, AuthApi(dio), tokens);
  await auth.restore();
  usePathUrlStrategy();
  runApp(
    MultiProvider(
      providers: [
        Provider<Dio>.value(value: dio),
        ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        Provider<AuthApi>.value(value: AuthApi(dio)),
        ProxyProvider<Dio, CatalogRepository>(
          update: (_, dio, __) => ApiCatalogRepository(dio),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              CatalogNotifier(context.read<CatalogRepository>())..load(),
        ),
      ],
      child: InactivityWatcher(
        onTimeout: auth.logout,
        child: const EnergyApp(),
      ),
    ),
  );
}

class EnergyApp extends StatelessWidget {
  const EnergyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Volt — каталог энергетиков',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff12ad73)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xfff5f7f5),
      fontFamily: 'Arial',
    ),
    routerConfig: buildRouter(context.read<AuthNotifier>()),
  );
}
