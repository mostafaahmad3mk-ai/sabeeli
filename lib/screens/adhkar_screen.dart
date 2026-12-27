import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/adhkar_data.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.isArabic});

  final bool isArabic;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  String _categoryId = AdhkarData.categories.first.id;
  final Map<String, int> _progress = {};

  List<Dhikr> get _items => AdhkarData.byCategory(_categoryId);

  void _tap(Dhikr dhikr) {
    final int current = _progress[dhikr.id] ?? 0;
    if (current >= dhikr.count) return;
    setState(() => _progress[dhikr.id] = current + 1);
  }

  void _resetCategory() {
    setState(() {
      for (final Dhikr dhikr in _items) {
        _progress.remove(dhikr.id);
      }
    });
  }

  Widget _categoryChips() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final AdhkarCategory category in AdhkarData.categories)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(
                  widget.isArabic ? category.nameAr : category.nameEn,
                ),
                selected: _categoryId == category.id,
                selectedColor: AppColors.green,
                labelStyle: TextStyle(
                  color: _categoryId == category.id
                      ? AppColors.black
                      : AppColors.white,
                ),
                onSelected: (_) {
                  setState(() => _categoryId = category.id);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _dhikrCard(Dhikr dhikr) {
    final int done = _progress[dhikr.id] ?? 0;
    final bool finished = done >= dhikr.count;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _tap(dhikr),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dhikr.textAr,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 20,
                  height: 1.8,
                  color: finished
                      ? AppColors.textSecondary
                      : AppColors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dhikr.source,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '$done / ${dhikr.count}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: finished
                          ? AppColors.green
                          : AppColors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Dhikr> items = _items;

    return Column(
      children: [
        _categoryChips(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: items.length,
            itemBuilder: (context, index) => _dhikrCard(items[index]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextButton.icon(
            onPressed: _resetCategory,
            icon: const Icon(Icons.refresh),
            label: Text(widget.isArabic ? 'إعادة' : 'Reset'),
          ),
        ),
      ],
    );
  }
}
