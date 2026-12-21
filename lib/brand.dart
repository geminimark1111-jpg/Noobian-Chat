import 'package:flutter/material.dart';

class NLogo extends StatelessWidget {
  const NLogo({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
      width: size, height: size, alignment: Alignment.center,
      decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: size / 14),
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(size / 3),
              topRight: Radius.circular(size / 3),
              bottomRight: Radius.circular(size / 3))),
      child: Text('N', textScaler: TextScaler.noScaling, style: TextStyle(
          color: Colors.white, fontSize: size * .55,
          fontWeight: FontWeight.w900, height: 1)));
}

class Banners extends StatefulWidget {
  const Banners({super.key});
  @override
  State<Banners> createState() => _BannersState();
}

class _BannersState extends State<Banners> {
  static const count = 8;
  final pages = PageController();
  int page = 0;
  @override
  void dispose() { pages.dispose(); super.dispose(); }

  void go(int i) => pages.animateToPage(i,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Column(children: [
        AspectRatio(aspectRatio: 2.18, child: ColoredBox(color: Colors.black,
          child: PageView.builder(
              controller: pages, itemCount: count,
              onPageChanged: (i) => setState(() => page = i),
              itemBuilder: (_, i) => Image.asset(
                  'assets/banners/${i + 1}.jpg', fit: BoxFit.contain)))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(tooltip: 'Предыдущий баннер',
              onPressed: page > 0 ? () => go(page - 1) : null,
              icon: const Icon(Icons.chevron_left)),
          Text('${page + 1} из $count'),
          IconButton(tooltip: 'Следующий баннер',
              onPressed: page < count - 1 ? () => go(page + 1) : null,
              icon: const Icon(Icons.chevron_right)),
        ]),
      ])));
}
