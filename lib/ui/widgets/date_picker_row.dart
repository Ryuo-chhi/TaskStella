import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';

/// White rounded row with calendar icon, label above value, and chevron/clear.
class DatePickerRow extends StatelessWidget {
  const DatePickerRow({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDateChanged,
    this.errorText,
    this.isOptional = true,
    this.includeTime = false,
  });

  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;
  final String? errorText;
  final bool isOptional;
  final bool includeTime;

  Future<void> _pickDate(BuildContext context) async {
    final initial = selectedDate ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !context.mounted) {
      return;
    }

    if (!includeTime) {
      onDateChanged(pickedDate);
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (pickedTime == null) {
      // Keep the picked date even if the user cancels the time dialog.
      onDateChanged(pickedDate);
      return;
    }

    onDateChanged(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null;
    final valueText = selectedDate == null
        ? (includeTime ? 'Select date & time' : 'Select date')
        : (includeTime
              ? formatDateAndTime(selectedDate!)
              : formatShortDate(selectedDate!));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              border: hasError
                  ? Border.all(color: colors.alert, width: 2)
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: AppTokens.space16 + AppTokens.space4,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        valueText,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selectedDate == null
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isOptional && selectedDate != null)
                  IconButton(
                    onPressed: () => onDateChanged(null),
                    tooltip: 'Clear date',
                    color: colors.textSecondary,
                    icon: const Icon(Icons.close),
                  )
                else
                  Icon(
                    Icons.chevron_right,
                    size: AppTokens.space16 + AppTokens.space4,
                    color: colors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppTokens.space8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                size: AppTokens.space16,
                color: colors.alert,
              ),
              const SizedBox(width: AppTokens.space4),
              Expanded(
                child: Text(
                  errorText!,
                  style: textTheme.bodySmall?.copyWith(color: colors.alert),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
