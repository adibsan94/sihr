import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sihr/source/env/env.dart';

/// Shared input decoration matching the Synergy HR green identity.
InputDecoration synergyInputDecoration({
  String? hintText,
  IconData? prefixIcon,
  Widget? suffixIcon,
  EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(
      fontFamily: 'JakartaSansMedium',
      fontSize: 14,
      color: synergyTextMuted,
    ),
    filled: true,
    fillColor: synergyBg,
    prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 19, color: synergyTextMuted) : null,
    suffixIcon: suffixIcon,
    contentPadding: contentPadding,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: synergyBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: synergyBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: hijau, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: synergyRed),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: synergyRed, width: 1.5),
    ),
  );
}

/// Metric item displayed inside [SynergySummaryCard].
class SynergySummaryMetric {
  final String label;
  final String value;
  final Color color;

  const SynergySummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// Tinted hero summary card with a status pill header and multi-column metrics.
class SynergySummaryCard extends StatelessWidget {
  final String title;
  final String trailingText;
  final List<SynergySummaryMetric> metrics;

  const SynergySummaryCard({
    super.key,
    required this.title,
    required this.trailingText,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: synergyPurpleLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: synergyPurpleLight2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(radius: 4, backgroundColor: synergyEmerald),
                    const SizedBox(width: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansBold',
                        fontSize: 10,
                        letterSpacing: 0.6,
                        color: synergyTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                trailingText,
                style: const TextStyle(
                  fontFamily: 'JakartaSansSemiBold',
                  fontSize: 12,
                  color: synergyPurple,
                ),
              ),
            ],
          ),
          if (metrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                for (int i = 0; i < metrics.length; i++) ...[
                  if (i > 0) Container(width: 1, height: 30, color: synergyPurpleLight2),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          metrics[i].value,
                          style: TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 20,
                            color: metrics[i].color,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metrics[i].label,
                          style: const TextStyle(
                            fontFamily: 'JakartaSansSemiBold',
                            fontSize: 10,
                            letterSpacing: 0.5,
                            color: synergyTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact pill badge with a colored indicator dot.
class SynergyStatusPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const SynergyStatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  /// Builds a status pill from standard approval status codes (0..3).
  factory SynergyStatusPill.fromApprovalStatus(
    int status, {
    String status1Label = "ACC Kepala",
  }) {
    if (status == 0) {
      return const SynergyStatusPill(
        label: "Pending",
        backgroundColor: synergyAmberBg,
        foregroundColor: synergyAmber,
      );
    }
    if (status == 1) {
      return SynergyStatusPill(
        label: status1Label,
        backgroundColor: synergyEmeraldBg,
        foregroundColor: synergyEmerald,
      );
    }
    if (status == 2) {
      return const SynergyStatusPill(
        label: "Rejected",
        backgroundColor: Color(0xFFFEE2E2),
        foregroundColor: synergyRed,
      );
    }
    return const SynergyStatusPill(
      label: "ACC HRD",
      backgroundColor: synergyBlueBg,
      foregroundColor: synergyBlue,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3.5, backgroundColor: foregroundColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 11,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Selectable horizontal filter pill chip.
class SynergyFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SynergyFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? hijau : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? hijau : synergyBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: selected ? 'JakartaSansBold' : 'JakartaSansMedium',
            fontSize: 12,
            color: selected ? Colors.white : synergyTextMuted,
          ),
        ),
      ),
    );
  }
}

/// Empty state card with circular icon badge, title, and subtitle.
class SynergyEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const SynergyEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: synergyBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: synergyPurpleLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: synergyPurple),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 15,
              color: synergyTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JakartaSansMedium',
              fontSize: 12,
              color: synergyTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered error state with retry action button.
class SynergyErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const SynergyErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline_rounded, size: 30, color: synergyRed),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JakartaSansMedium',
                fontSize: 14,
                color: synergyTextMuted,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Coba Lagi", style: TextStyle(fontFamily: 'JakartaSansSemiBold')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Key-value row used inside Synergy cards.
class SynergyInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final double labelWidth;

  const SynergyInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 86,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'JakartaSansMedium',
              fontSize: 12,
              color: synergyTextMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'JakartaSansSemiBold',
              fontSize: 13,
              color: synergyTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom-pinned white bar with a full-width primary pill button.
class SynergyBottomActionBar extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  const SynergyBottomActionBar({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: synergyBorder)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: hijau,
            disabledBackgroundColor: hijau.withValues(alpha: 0.6),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Icon(icon, size: 22),
          label: Text(
            label,
            style: const TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 15,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean rounded search input field for list & tab screens.
class SynergySearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  const SynergySearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: 'JakartaSansMedium',
        fontSize: 14,
        color: synergyTextPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'JakartaSansMedium',
          fontSize: 13.5,
          color: synergyTextMuted,
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: synergyTextMuted),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged('');
                  onClear?.call();
                },
                icon: const Icon(Icons.close_rounded, size: 18, color: synergyTextMuted),
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: synergyBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: synergyBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: hijau, width: 1.5),
        ),
      ),
    );
  }
}

/// Full-width primary submit button with built-in loading state to prevent double-taps.
class SynergySubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;
  final IconData? icon;
  final double height;

  const SynergySubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final Widget child = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
          )
        : icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontFamily: 'JakartaSansBold',
                    ),
                  ),
                ],
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'JakartaSansBold',
                ),
              );

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: hijau,
          disabledBackgroundColor: hijau.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: child,
      ),
    );
  }
}

/// Checks whether [date] falls inside [range] (inclusive by calendar day).
bool synergyIsWithinDateRange(DateTime? date, DateTimeRange? range) {
  if (range == null) return true;
  if (date == null) return false;
  final d = DateTime(date.year, date.month, date.day);
  final start = DateTime(range.start.year, range.start.month, range.start.day);
  final end = DateTime(range.end.year, range.end.month, range.end.day);
  return !d.isBefore(start) && !d.isAfter(end);
}

/// Pill button that opens a Synergy-themed date range picker and supports clearing.
class SynergyDateRangePill extends StatelessWidget {
  final DateTimeRange? selectedRange;
  final ValueChanged<DateTimeRange?> onChanged;

  const SynergyDateRangePill({
    super.key,
    required this.selectedRange,
    required this.onChanged,
  });

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    DateTime? tempStart = selectedRange?.start;
    DateTime? tempEnd = selectedRange?.end;

    final DateTimeRange? picked = await showDialog<DateTimeRange>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickStart() async {
              final d = await showDatePicker(
                context: context,
                initialDate: tempStart ?? now,
                firstDate: DateTime(now.year - 3),
                lastDate: DateTime(now.year + 2),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: hijau,
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: synergyTextPrimary,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (d != null) {
                setDialogState(() {
                  tempStart = d;
                  if (tempEnd != null && tempEnd!.isBefore(d)) {
                    tempEnd = d;
                  }
                });
              }
            }

            Future<void> pickEnd() async {
              final minDate = tempStart ?? DateTime(now.year - 3);
              final initial = (tempEnd != null && !tempEnd!.isBefore(minDate)) ? tempEnd! : minDate;
              final d = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: minDate,
                lastDate: DateTime(now.year + 2),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: hijau,
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: synergyTextPrimary,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (d != null) {
                setDialogState(() {
                  tempEnd = d;
                  tempStart ??= d;
                });
              }
            }

            final bool canConfirm = tempStart != null && tempEnd != null;

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Select range",
                      style: TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 12,
                        color: synergyTextMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Date Range",
                          style: TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 22,
                            color: synergyTextPrimary,
                          ),
                        ),
                        Icon(Icons.calendar_today_rounded, size: 22, color: synergyPurple),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _DateBoxField(
                            label: "Start Date",
                            value: tempStart != null ? DateFormat('dd/MM/yyyy').format(tempStart!) : null,
                            onTap: pickStart,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DateBoxField(
                            label: "End Date",
                            value: tempEnd != null ? DateFormat('dd/MM/yyyy').format(tempEnd!) : null,
                            onTap: pickEnd,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (tempStart != null || tempEnd != null) ...[
                          TextButton(
                            onPressed: () {
                              setDialogState(() {
                                tempStart = null;
                                tempEnd = null;
                              });
                            },
                            child: const Text(
                              "Reset",
                              style: TextStyle(fontFamily: 'JakartaSansSemiBold', color: synergyRed),
                            ),
                          ),
                          const Spacer(),
                        ],
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(fontFamily: 'JakartaSansSemiBold', color: synergyTextMuted),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton(
                          onPressed: canConfirm
                              ? () => Navigator.of(dialogContext).pop(
                                    DateTimeRange(start: tempStart!, end: tempEnd!),
                                  )
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hijau,
                            disabledBackgroundColor: hijau.withValues(alpha: 0.35),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            "OK",
                            style: TextStyle(fontFamily: 'JakartaSansBold'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasRange = selectedRange != null;
    final String label = hasRange
        ? "${DateFormat('dd MMM').format(selectedRange!.start)} - ${DateFormat('dd MMM yy').format(selectedRange!.end)}"
        : "Tanggal";

    return InkWell(
      onTap: () => _pickRange(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: hasRange ? synergyPurpleLight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: hasRange ? hijau : synergyBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 18,
              color: hasRange ? hijau : synergyTextMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: hasRange ? 'JakartaSansBold' : 'JakartaSansSemiBold',
                fontSize: 12.5,
                color: hasRange ? hijau : synergyTextPrimary,
              ),
            ),
            if (hasRange) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => onChanged(null),
                child: const Icon(Icons.close_rounded, size: 16, color: hijau),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DateBoxField extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _DateBoxField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontFamily: 'JakartaSansSemiBold',
            fontSize: 12,
            color: hasValue ? hijau : synergyTextMuted,
          ),
          filled: true,
          fillColor: synergyBg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: hasValue ? hijau : synergyBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: hasValue ? hijau : synergyBorder, width: hasValue ? 1.5 : 1),
          ),
        ),
        child: Text(
          value ?? "Pilih tanggal",
          style: TextStyle(
            fontFamily: hasValue ? 'JakartaSansSemiBold' : 'JakartaSansMedium',
            fontSize: 13,
            color: hasValue ? synergyTextPrimary : synergyTextMuted,
          ),
        ),
      ),
    );
  }
}
