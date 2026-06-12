import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';

// ── Status tag chip ───────────────────────────────────────────────────────────
class StatusTag extends StatelessWidget {
  const StatusTag(this.status, {super.key});

  final PatientStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      PatientStatus.critical => ('CRÍTICO', AppColors.red, Colors.white),
      PatientStatus.attention => ('ATENCIÓN', AppColors.yellow, const Color(0xFF141414)),
      PatientStatus.stable => ('ESTABLE', AppColors.green, const Color(0xFF141414)),
    };
    return _TagChip(label: label, bg: bg, fg: fg);
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: AppTextStyles.mono(size: 9, weight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class MutedTag extends StatelessWidget {
  const MutedTag(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: AppTextStyles.mono(size: 9, color: AppColors.muted),
      ),
    );
  }
}

// ── Pulsing dot (critical indicator) ─────────────────────────────────────────
class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key, this.color = AppColors.red, this.size = 8});
  final Color color;
  final double size;

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _anim,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      );
}

// ── Vital metric tile ─────────────────────────────────────────────────────────
class VitalTile extends StatelessWidget {
  const VitalTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.accent,
    this.alert = false,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;
  final Color? accent;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: accent ?? color, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.uiCaption),
                const Gap(2),
                RichText(
                  text: TextSpan(
                    text: value,
                    style: AppTextStyles.mono(
                        size: 18, weight: FontWeight.w700, color: color),
                    children: [
                      TextSpan(
                        text: '  $unit',
                        style: AppTextStyles.mono(
                            size: 9, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (alert)
            Text('↑',
                style: AppTextStyles.mono(size: 12, color: color)),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: AppTextStyles.mono(
              size: 9, color: AppColors.muted),
        ),
      );
}

// ── Stat card (dashboard summary numbers) ─────────────────────────────────────
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: AppTextStyles.mono(
                  size: 22, weight: FontWeight.w700, color: color)),
          const Gap(2),
          Text(label, style: AppTextStyles.uiCaption),
        ],
      ),
    );
  }
}

// ── Critical alert banner ─────────────────────────────────────────────────────
class CriticalBanner extends StatelessWidget {
  const CriticalBanner({
    super.key,
    required this.message,
    required this.sub,
    this.onTap,
  });

  final String message;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A0808),
          border: Border.all(color: AppColors.red),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            PulsingDot(color: AppColors.red, size: 14),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message,
                      style: AppTextStyles.ui(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AppColors.red)),
                  Text(sub, style: AppTextStyles.uiCaption),
                ],
              ),
            ),
            Text('VER →',
                style: AppTextStyles.ui(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AppColors.red)),
          ],
        ),
      ),
    );
  }
}

// ── Primary action button ─────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.pink,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.ui(
              size: 13,
              weight: FontWeight.w700,
              color: color == AppColors.pink
                  ? const Color(0xFF141414)
                  : Colors.white),
        ),
      ),
    );
  }
}
