import 'package:flutter/material.dart';

import '../theme.dart';

class _Entry {
  const _Entry(this.name, this.role, this.license, this.url);
  final String name;
  final String role;
  final String license;
  final String url;
}

// Keep in sync with the models/libraries actually shipped.
// TODO(before release): verify every licence below against the upstream
// repository, especially the model licences, since the app is sold.
const _entries = <_Entry>[
  _Entry('گفتا (این برنامه)', 'کد برنامه',
      'مجوز مخزن را اینجا بنویسید (مثلاً GPL-3.0 یا Apache-2.0)',
      'https://github.com/'),
  _Entry('sherpa-onnx', 'موتور تشخیص گفتار روی دستگاه', 'Apache-2.0',
      'https://github.com/k2-fsa/sherpa-onnx'),
  _Entry('Shenava Rizeh', 'مدل تشخیص گفتار فارسی',
      'نسخه ۱٫۰: Apache-2.0 (نسخهٔ مورد استفاده را بررسی کنید)',
      'https://huggingface.co/Reza2kn/Shenava-Rizeh-v1.6'),
  _Entry('SenseVoice', 'مدل چینی و ژاپنی',
      'مجوز مدل FunASR (شرایط را بررسی کنید)',
      'https://github.com/FunAudioLLM/SenseVoice'),
  _Entry('NVIDIA Parakeet TDT 0.6B v2', 'مدل انگلیسی', 'CC-BY-4.0',
      'https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2'),
  _Entry('Silero VAD', 'تشخیص بخش‌های گفتاری', 'MIT',
      'https://github.com/snakers4/silero-vad'),
  _Entry('Flutter', 'چارچوب برنامه', 'BSD-3-Clause',
      'https://github.com/flutter/flutter'),
];

class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مجوزها')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          for (final e in _entries)
            ListTile(
              title: Text(e.name),
              subtitle: Text('${e.role}\n${e.license}',
                  style: const TextStyle(color: Ink.muted)),
              isThreeLine: true,
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.article_outlined, color: Ink.violet),
            title: const Text('مجوز سایر کتابخانه‌ها'),
            subtitle: const Text('فهرست کامل بسته‌های Dart و Flutter',
                style: TextStyle(color: Ink.muted)),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'گفتا',
            ),
          ),
        ],
      ),
    );
  }
}
