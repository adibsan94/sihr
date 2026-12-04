import 'package:flutter/material.dart';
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
  final VoidCallback onPressed;

  const SynergyBottomActionBar({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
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
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: hijau,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(icon, size: 22),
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
