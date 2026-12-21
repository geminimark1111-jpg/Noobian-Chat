import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth.dart';
import 'games.dart';

const url = String.fromEnvironment('SUPABASE_URL',
    defaultValue: 'https://gcqsakpqpevwpqqiudoy.supabase.co');
const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_l-RKHE8GT2XL-WYSlDKqog_OAzKBuL8');
SupabaseClient get db => Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (url.isEmpty || anonKey.isEmpty) {
    runApp(const MaterialApp(home: Scaffold(body: Center(
        child: Text('Не заданы SUPABASE_URL и SUPABASE_ANON_KEY')))));
    return;
  }
  await Supabase.initialize(url: url, anonKey: anonKey);
  runApp(MaterialApp(
    title: 'Noobian Chat',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8FC7E8), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF0C141C),
    ),
    home: StreamBuilder<AuthState>(
      stream: db.auth.onAuthStateChange,
      builder: (_, __) => db.auth.currentSession == null
          ? const AuthScreen()
          : const GamesScreen(),
    ),
  ));
}

void toast(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Widget retry(String text, VoidCallback onTap) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(text),
      TextButton(onPressed: onTap, child: const Text('Повторить')),
    ]));
