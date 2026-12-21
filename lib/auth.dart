import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'brand.dart';
import 'main.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool signUp = false, busy = false;

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      if (signUp) {
        final r = await db.auth.signUp(
            email: email.text.trim(), password: password.text);
        if (r.session == null && mounted) {
          toast(context, 'Подтвердите email по ссылке из письма');
        }
      } else {
        await db.auth.signInWithPassword(
            email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) {
      if (mounted) toast(context, e.message);
    } catch (_) {
      if (mounted) toast(context, 'Нет связи с сервером');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(children: [
            const NLogo(size: 72),
            const SizedBox(height: 16),
            Text('Noobian Chat', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 24),
            TextField(controller: email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: password, obscureText: true,
                decoration: const InputDecoration(labelText: 'Пароль')),
            const SizedBox(height: 24),
            FilledButton(onPressed: busy ? null : submit,
                child: Text(signUp ? 'Зарегистрироваться' : 'Войти')),
            TextButton(onPressed: () => setState(() => signUp = !signUp),
                child: Text(signUp ? 'У меня есть аккаунт' : 'Создать аккаунт')),
          ]),
        ),
      )));
}
