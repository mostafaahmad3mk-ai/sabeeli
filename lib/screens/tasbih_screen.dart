import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../services/tasbih_service.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key, required this.isArabic});

  final bool isArabic;

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  final TasbihService _service = TasbihService.instance;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _service.load();
    if (!mounted) return;
    setState(() => _loaded = true);
  }

  Future<void> _tap() async {
    final bool reached = await _service.increment();
    if (reached) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _reset() async {
    await _service.reset();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _chooseTarget() async {
    final TextEditingController controller =
        TextEditingController(text: _service.target.toString());

    final String? result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(widget.isArabic ? 'الهدف' : 'Target'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: Text(widget.isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    final int? value = int.tryParse(result ?? '');
    if (value != null) {
      await _service.setTarget(value);
      if (!mounted) return;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.isArabic ? 'الإجمالي' : 'Total',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            '${_service.total}',
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _tap,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.card,
                border: Border.all(color: AppColors.green, width: 3),
              ),
              alignment: Alignment.center,
              child: Text(
                '${_service.count}',
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '${widget.isArabic ? 'الهدف' : 'Target'}: ${_service.target}',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: Text(widget.isArabic ? 'إعادة' : 'Reset'),
              ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: _chooseTarget,
                icon: const Icon(Icons.flag),
                label: Text(widget.isArabic ? 'الهدف' : 'Target'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
