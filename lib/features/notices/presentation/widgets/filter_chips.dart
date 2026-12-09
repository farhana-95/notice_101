import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';

class FilterChips extends StatelessWidget {
  const FilterChips(
      {super.key, required this.selected, required this.onSelected});

  final NoticeFilter selected;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              label: Text('filter.${filter.name}'.tr()),
              selected: filter == selected,
              labelStyle: TextStyle(
                color: filter == selected ? scheme.onPrimary : scheme.onSurface,
              ),
              onSelected: (_) => onSelected(filter),
            ),
        ],
      ),
    );
  }
}
