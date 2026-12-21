import 'package:flutter/material.dart';
import 'main.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.game});
  final Map<String, dynamic> game;
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final input = TextEditingController();
  final authors = <String, Map<String, dynamic>>{};
  final asked = <String>{};
  late Stream<List<Map<String, dynamic>>> messages = open();
  bool sending = false;

  Stream<List<Map<String, dynamic>>> open() => db.from('game_messages')
      .stream(primaryKey: ['id'])
      .eq('game_id', widget.game['id'])
      .order('created_at', ascending: false)
      .limit(100);

  Future<void> loadAuthors(List<Map<String, dynamic>> list) async {
    final ids = list.map((m) => m['author_id']).whereType<String>()
        .where((id) => !asked.contains(id)).toSet().toList();
    if (ids.isEmpty) return;
    asked.addAll(ids);
    try {
      final rows = await db.from('profiles')
          .select('id, username, display_name, avatar_url').inFilter('id', ids);
      for (final r in rows) { authors[r['id']] = r; }
      if (mounted) setState(() {});
    } catch (_) {
      asked.removeAll(ids);
    }
  }

  Future<void> send() async {
    final body = input.text.trim();
    if (body.isEmpty || sending) return;
    setState(() => sending = true);
    try {
      await db.from('game_messages').insert({'game_id': widget.game['id'],
        'author_id': db.auth.currentUser!.id, 'body': body});
      input.clear();
    } catch (_) {
      if (mounted) toast(context, 'Сообщение не отправлено');
    }
    if (mounted) setState(() => sending = false);
  }

  Widget message(Map<String, dynamic> m) {
    final id = m['author_id'];
    final a = authors[id];
    final name = id == null ? 'Удалённый пользователь'
        : a?['display_name'] ?? a?['username'] ?? '…';
    final avatar = a?['avatar_url'] as String?;
    final t = DateTime.parse(m['created_at']).toLocal();
    String two(int n) => '$n'.padLeft(2, '0');
    return ListTile(
      leading: CircleAvatar(
        foregroundImage: avatar == null || avatar.isEmpty
            ? null : NetworkImage(avatar),
        child: const Icon(Icons.person),
      ),
      title: Text('$name  ${two(t.day)}.${two(t.month)} ${two(t.hour)}:${two(t.minute)}',
          style: Theme.of(context).textTheme.labelMedium),
      subtitle: SelectableText('${m['body']}',
          style: Theme.of(context).textTheme.bodyLarge),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.game['name']}')),
    body: SafeArea(child: Column(children: [
      Expanded(child: StreamBuilder(stream: messages, builder: (c, s) {
        if (s.hasError) {
          return retry('Связь с чатом потеряна',
              () => setState(() { messages = open(); }));
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        if (s.data!.isEmpty) return const Center(child: Text('Напишите первое сообщение'));
        loadAuthors(s.data!);
        return ListView(reverse: true, children: s.data!.map(message).toList());
      })),
      Padding(padding: const EdgeInsets.all(8), child: Row(children: [
        Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4,
            decoration: const InputDecoration(hintText: 'Сообщение'))),
        IconButton(tooltip: 'Отправить', onPressed: sending ? null : send,
            icon: const Icon(Icons.send)),
      ])),
    ])),
  );
}
