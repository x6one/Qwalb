import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../model/project.dart';
import '../render/pdf_export.dart';
import '../theme/tokens.dart';

class ExportScreen extends StatefulWidget {
  final Project project;
  const ExportScreen({super.key, required this.project});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> with SingleTickerProviderStateMixin {
  late final AnimationController progress = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  Uint8List? bytes;
  String? error;

  var started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    if (!QawalibMotion.reduce(context)) progress.repeat();
    _run();
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    try {
      final data = await Documents.build(widget.project);
      if (!mounted) return;
      progress.stop();
      setState(() => bytes = data);
      HapticFeedback.mediumImpact();
    } catch (_) {
      if (!mounted) return;
      progress.stop();
      setState(() => error = 'تعذّر تجهيز الملف. قلّل حجم الصور أو عدد النسخ ثم أعد المحاولة.');
    }
  }

  Future<void> _save() async {
    final data = bytes;
    if (data == null) return;
    await FilePicker.platform.saveFile(fileName: 'qawalib-${widget.project.id}.pdf', bytes: data);
  }

  Future<void> _share() async {
    final data = bytes;
    if (data == null) return;
    await Printing.sharePdf(bytes: data, filename: 'qawalib-${widget.project.id}.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('ملف الطباعة')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: error != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: scheme.error, size: 42),
                    const SizedBox(height: 12),
                    Text(error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () {
                      setState(() => error = null);
                      _run();
                    }, child: const Text('إعادة المحاولة')),
                  ],
                )
              : bytes == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: scheme.primary,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('نجهّز ملف الطباعة', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('يبقى الملف على جهازك.', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                )
              : ExportSuccess(onSave: _save, onShare: _share),
        ),
      ),
    );
  }
}

class ExportSuccess extends StatefulWidget {
  final VoidCallback onSave;
  final VoidCallback onShare;
  const ExportSuccess({super.key, required this.onSave, required this.onShare});

  @override
  State<ExportSuccess> createState() => _ExportSuccessState();
}

class _ExportSuccessState extends State<ExportSuccess> with SingleTickerProviderStateMixin {
  late final AnimationController burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  var started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    if (!QawalibMotion.reduce(context)) burst.forward();
  }

  @override
  void dispose() {
    burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: burst,
      builder: (context, _) {
        final scale = QawalibMotion.reduce(context) ? 1.0 : Curves.easeOutBack.transform(burst.value);
        return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.scale(
          scale: scale,
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: scheme.secondary.withValues(alpha: 0.55), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 46, color: scheme.onSurface),
          ),
        ),
        const SizedBox(height: 18),
        Text('الملف جاهز', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'اختر الحجم الفعلي ١٠٠٪ من إعدادات الطابعة، وجرّب ورقة قبل الدفعة.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: widget.onSave, icon: const Icon(Icons.save_alt), label: const Text('حفظ PDF'))),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: widget.onShare, icon: const Icon(Icons.ios_share), label: const Text('مشاركة'))),
      ],
    );
      },
    );
  }
}
