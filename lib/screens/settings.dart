import 'package:flutter/material.dart';

import '../settings_store.dart';
import '../theme.dart';
import 'licenses.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Support + purchase.
            _Tile(
              icon: Icons.support_agent_rounded,
              title: 'تیکت',
              subtitle: 'مشکل خود را برای ما ثبت کنید',
              onTap: () {
                // TODO: open ticket screen (POST to ticket API).
              },
            ),
            _Tile(
              icon: Icons.workspace_premium_rounded,
              title: 'خرید برنامه',
              subtitle: '۷۵٬۰۰۰ تومان، پرداخت از طریق کافه‌بازار',
              onTap: () {
                // TODO: Cafe Bazaar purchase via Poolakey.
              },
            ),
            const _Section('متن'),
            SwitchListTile(
              title: const Text('اصلاح غلط املایی'),
              value: settings.fixSpelling,
              onChanged: settings.setFixSpelling,
            ),
            SwitchListTile(
              title: const Text('نقطه‌گذاری'),
              value: settings.punctuation,
              onChanged: settings.setPunctuation,
            ),
            SwitchListTile(
              title: const Text('عدد به رقم'),
              subtitle: const Text('«بیست و دو» به «۲۲» تبدیل می‌شود'),
              value: settings.numbersToDigits,
              onChanged: settings.setNumbersToDigits,
            ),
            _Tile(
              icon: Icons.menu_book_rounded,
              title: 'واژه‌نامه شخصی',
              subtitle: 'کلمات ثابت و تخصصی که باید درست نوشته بشن',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DictionaryScreen(settings: settings))),
            ),
            const _Section('نمایش'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('چیدمان تاریخچه'),
                  const SizedBox(height: 10),
                  SegmentedButton<HistoryLayout>(
                    showSelectedIcon: false,
                    segments: [
                      for (final l in HistoryLayout.values)
                        ButtonSegment(value: l, label: Text(l.label)),
                    ],
                    selected: {settings.layout},
                    onSelectionChanged: (s) => settings.setLayout(s.first),
                  ),
                ],
              ),
            ),
            const _Section('درباره'),
            _Tile(
              icon: Icons.gavel_rounded,
              title: 'مجوزها',
              subtitle: 'مدل‌ها و کتابخانه‌های استفاده‌شده',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LicensesScreen())),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 6),
        child: Text(label,
            style: const TextStyle(
                color: Ink.blue, fontWeight: FontWeight.w700, fontSize: 13)),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: Ink.violet),
        title: Text(title),
        subtitle: Text(subtitle, style: const TextStyle(color: Ink.muted)),
        trailing: const Icon(Icons.chevron_left_rounded, color: Ink.muted),
        onTap: onTap,
      );
}

class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key, required this.settings});
  final SettingsStore settings;

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final word = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Ink.surfaceHi,
        title: const Text('افزودن کلمه'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('افزودن')),
        ],
      ),
    );
    if (word != null) settings.addWord(word);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('واژه‌نامه شخصی')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('افزودن کلمه'),
      ),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('کلمات ثابت و تخصصی که باید درست نوشته بشن',
                  style: TextStyle(color: Ink.muted)),
            ),
            for (final w in settings.dictionary)
              ListTile(
                title: Text(w),
                trailing: IconButton(
                  tooltip: 'حذف',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => settings.removeWord(w),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
