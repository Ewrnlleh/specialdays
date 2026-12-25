import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/prayer_times.dart';
import '../providers/special_days_providers.dart';
import 'paper_dialog.dart';
import 'pressable.dart';

/// Lets the visitor choose one of the 81 provinces for the prayer times.
class CityPicker extends ConsumerStatefulWidget {
  const CityPicker({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => const CityPicker(),
      );

  @override
  ConsumerState<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends ConsumerState<CityPicker> {
  String _query = '';

  void _choose(TurkishCity city) {
    ref.read(appSettingsProvider.notifier).setSelectedCity(city.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final current = ref.watch(selectedCityProvider);
    final matches = TurkishCity.search(_query);

    return PaperDialog(
      title: 'İl seç',
      width: 420,
      fills: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              autofocus: true,
              textInputAction: TextInputAction.done,
              onChanged: (value) => setState(() => _query = value),
              onSubmitted: (_) {
                if (_query.trim().isNotEmpty && matches.isNotEmpty) {
                  _choose(matches.first);
                }
              },
              decoration: const InputDecoration(
                labelText: 'İl adı ya da plaka',
                hintText: 'Trabzon ya da 61',
              ),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        '“${_query.trim()}” ile eşleşen bir il yok. '
                        'Plaka 01 ile 81 arasında olmalı.',
                        textAlign: TextAlign.center,
                        style: AppType.body(16, color: c.inkSoft),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: matches.length,
                    itemBuilder: (context, index) => _CityRow(
                      city: matches[index],
                      selected: matches[index].id == current.id,
                      onTap: () => _choose(matches[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CityRow extends StatelessWidget {
  final TurkishCity city;
  final bool selected;
  final VoidCallback onTap;

  const _CityRow({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final color = selected ? c.onAccent : c.ink;
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: selected ? c.accent : null,
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                city.plateLabel,
                style: AppType.table(20, color: color),
              ),
            ),
            Expanded(
              child: Text(
                city.name,
                style: AppType.body(16.5, color: color, strong: true),
              ),
            ),
            if (selected) Icon(Icons.check_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
