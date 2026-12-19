import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../settings_store.dart';
import '../theme.dart';
import 'settings.dart';

/// One finished transcription. Replace with a database model later.
class HistoryItem {
  HistoryItem(this.title, this.text, this.when);
  final String title;
  final String text;
  final DateTime when;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings});
  final SettingsStore settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  bool _recording = false;
  final List<HistoryItem> _history = []; // TODO: load from database

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _toggleRecording() {
    setState(() => _recording = !_recording);
    // TODO: start/stop microphone + VAD + sherpa-onnx recogniser.
  }

  void _importFile() {
    // TODO: file_picker -> decode to 16 kHz mono -> recogniser.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.settings,
          builder: (context, _) {
            final layout = widget.settings.layout;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _topBar(context)),
                SliverToBoxAdapter(child: _micStage()),
                SliverToBoxAdapter(child: _importButton()),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 28, 20, 8),
                    child: Text('تاریخچه',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                if (_history.isEmpty)
                  const SliverToBoxAdapter(child: _EmptyHistory())
                else if (layout == HistoryLayout.list)
                  SliverList.builder(
                    itemCount: _history.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: _HistoryTile(item: _history[i]),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: layout.columns,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: layout == HistoryLayout.grid2x2
                            ? 1.1
                            : 0.85,
                      ),
                      itemCount: _history.length,
                      itemBuilder: (_, i) => _HistoryTile(
                          item: _history[i], compact: true),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Text('گفتا',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const Spacer(),
            IconButton(
              tooltip: 'تنظیمات',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SettingsScreen(settings: widget.settings))),
            ),
          ],
        ),
      );

  Widget _micStage() => SizedBox(
        height: 300,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _anim,
                builder: (_, __) => CustomPaint(
                  painter: WavePainter(
                    phase: _anim.value * 2 * math.pi,
                    energy: _recording ? 1.0 : 0.25,
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: _recording ? 'توقف ضبط' : 'شروع ضبط',
              child: GestureDetector(
                onTap: _toggleRecording,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: _recording ? 148 : 132,
                  height: _recording ? 148 : 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Ink.surface,
                    border: Border.all(
                      color: _recording ? Ink.pink : Ink.line,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_recording ? Ink.pink : Ink.violet)
                            .withOpacity(0.45),
                        blurRadius: _recording ? 48 : 28,
                      ),
                    ],
                  ),
                  child: ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Ink.blue, Ink.pink],
                    ).createShader(r),
                    child: const Icon(Icons.mic_rounded,
                        size: 72, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _importButton() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _importFile,
            icon: const Icon(Icons.audio_file_rounded),
            label: const Text('وارد کردن فایل صوتی یا ویدیو'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Ink.text,
              side: const BorderSide(color: Ink.line, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      );
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Text(
          'هنوز متنی نساخته‌اید. میکروفون را بزنید یا یک فایل وارد کنید.',
          style: TextStyle(color: Ink.muted),
        ),
      );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item, this.compact = false});
  final HistoryItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Ink.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Ink.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Expanded2(
              compact: compact,
              child: Text(item.text,
                  maxLines: compact ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Ink.muted)),
            ),
            // TODO: copy / share / export (txt, pdf, docx) actions.
          ],
        ),
      );
}

/// Expands inside grid cells, wraps tightly inside list rows.
class Expanded2 extends StatelessWidget {
  const Expanded2({super.key, required this.compact, required this.child});
  final bool compact;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      compact ? Expanded(child: child) : child;
}

/// Three layered sine waves, blue -> violet -> pink.
class WavePainter extends CustomPainter {
  WavePainter({required this.phase, required this.energy});
  final double phase;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    for (var i = 0; i < Ink.wave.length; i++) {
      final path = Path()..moveTo(0, mid);
      final amp = (22.0 + i * 14) * energy;
      final freq = 1.6 + i * 0.7;
      final shift = phase * (1 + i * 0.5) * (i.isEven ? 1 : -1);
      for (double x = 0; x <= size.width; x += 3) {
        final t = x / size.width;
        final envelope = math.sin(t * math.pi); // calm at the edges
        final y = mid +
            math.sin(t * 2 * math.pi * freq + shift) * amp * envelope;
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = Ink.wave[i].withOpacity(0.85)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    }
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.phase != phase || old.energy != energy;
}
