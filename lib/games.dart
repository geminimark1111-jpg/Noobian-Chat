import 'package:flutter/material.dart';
import 'brand.dart';
import 'chat.dart';
import 'main.dart';

int? placeId(String link) {
  final u = Uri.tryParse(link.trim());
  if (u == null || u.scheme != 'https') return null;
  if (u.host != 'roblox.com' && u.host != 'www.roblox.com') return null;
  final i = u.pathSegments.indexOf('games');
  if (i < 0 || i + 1 >= u.pathSegments.length) return null;
  return int.tryParse(u.pathSegments[i + 1]);
}

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});
  @override
  State<GamesScreen> createState() => _GamesState();
}

class _GamesState extends State<GamesScreen> {
  String query = '';
  late Future<List<Map<String, dynamic>>> games = load();

  // Строка профиля нужна для внешних ключей игр и сообщений
  Future<List<Map<String, dynamic>>> load() async {
    final id = db.auth.currentUser!.id;
    if (await db.from('profiles').select('id').eq('id', id).maybeSingle() == null) {
      final name = 'user_${id.substring(0, 8)}';
      await db.from('profiles')
          .insert({'id': id, 'username': name, 'display_name': name});
    }
    return db.from('games').select().order('name');
  }

  void reload() => setState(() { games = load(); });

  Future<void> add() async {
    final name = TextEditingController(), link = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Добавить игру'),
      content: SingleChildScrollView(child: Column(children: [
        TextField(controller: name,
            decoration: const InputDecoration(labelText: 'Название')),
        TextField(controller: link,
            decoration: const InputDecoration(labelText: 'Ссылка Roblox')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(c, true),
          child: const Text('Добавить'))],
    ));
    if (ok != true || !mounted) return;
    final id = placeId(link.text);
    if (id == null || name.text.trim().isEmpty) {
      return toast(context, 'Нужны название и ссылка вида roblox.com/games/…');
    }
    try {
      await db.from('games').insert({
        'roblox_place_id': id, 'name': name.text.trim(),
        'roblox_url': link.text.trim(), 'added_by': db.auth.currentUser!.id,
      });
      reload();
    } catch (_) {
      if (mounted) toast(context, 'Не добавлено: игра уже есть или нет связи');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Row(children: [
      NLogo(), SizedBox(width: 10),
      Flexible(child: Text('Noobian Chat', overflow: TextOverflow.ellipsis)),
    ]), actions: [
      IconButton(tooltip: 'Обновить', onPressed: reload,
          icon: const Icon(Icons.refresh)),
      IconButton(tooltip: 'Выйти', onPressed: () => db.auth.signOut(),
          icon: const Icon(Icons.logout)),
    ]),
    floatingActionButton: FloatingActionButton.extended(
        onPressed: add, label: const Text('Добавить игру')),
    body: ListView(padding: const EdgeInsets.only(bottom: 96), children: [
      const Banners(),
      Padding(padding: const EdgeInsets.all(16), child: TextField(
        onChanged: (v) => setState(() => query = v.toLowerCase()),
        decoration: const InputDecoration(
            hintText: 'Найти игру', prefixIcon: Icon(Icons.search)),
      )),
      FutureBuilder(future: games, builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) return retry('Не удалось загрузить игры', reload);
        final list = s.data!.where((g) =>
            '${g['name']}'.toLowerCase().contains(query)).toList();
        if (list.isEmpty) return const Center(child: Text('Игр не найдено'));
        return Column(children: [
          for (var i = 0; i < list.length; i++) ListTile(
            title: Text('${list[i]['name']}'),
            subtitle: const Text('Чат сообщества'),
            onTap: () => Navigator.push(c, MaterialPageRoute(
                builder: (_) => ChatScreen(game: list[i]))),
          ),
        ]);
      }),
    ]),
  );
}
