import 'package:material_ui/material_ui.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../theme.dart';

enum ButtonKind { primary, secondary, ghost }

class CooButton extends StatelessWidget {
  const CooButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(CooRadius.sm),
    );
    // No colour here: the button's foreground colour decides it (white on coral, ink on outline).
    final text = Text(
      label,
      style: const TextStyle(
        fontFamily: cooFont,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
    final size = Size(expand ? double.infinity : 0, 52);
    final button = switch (kind) {
      ButtonKind.primary => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: CooColors.brand,
          foregroundColor: CooColors.white,
          disabledBackgroundColor: CooColors.brand.withValues(alpha: 0.35),
          disabledForegroundColor: CooColors.white,
          minimumSize: size,
          shape: shape,
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
        child: text,
      ),
      ButtonKind.secondary => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: CooColors.ink,
          minimumSize: size,
          shape: shape,
          side: const BorderSide(color: CooColors.ink),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
        child: text,
      ),
      ButtonKind.ghost => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: CooColors.ink,
          minimumSize: size,
          shape: shape,
        ),
        child: text,
      ),
    };
    return button;
  }
}

class CooChip extends StatelessWidget {
  const CooChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? CooColors.ink : CooColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? CooColors.ink : const Color(0xFFDDDDDD),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: CooText.smallBold.copyWith(
                color: selected ? CooColors.white : CooColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round white button with a shadow, used over hero images and in headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CooColors.white,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black38,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, size: 18, color: CooColors.ink),
        onPressed: onPressed,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class CheckCircle extends StatelessWidget {
  const CheckCircle({
    super.key,
    required this.checked,
    this.ring = const Color(0xFFCFCFCF),
  });
  final bool checked;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? CooColors.teal : null,
        border: Border.all(color: checked ? CooColors.teal : ring, width: 2),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, size: 16, color: CooColors.white)
          : null,
    );
  }
}

class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onTap,
    this.sub,
  });
  final String label;
  final String? sub;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CooRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                CheckCircle(checked: checked),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: CooText.bodyBold.copyWith(
                          color: checked ? CooColors.muted : CooColors.ink,
                        ),
                      ),
                      if (sub != null)
                        Text(
                          sub!,
                          style: CooText.small.copyWith(color: CooColors.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CooCard extends StatelessWidget {
  const CooCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: CooColors.white,
      borderRadius: BorderRadius.circular(CooRadius.md),
      border: Border.all(color: CooColors.line),
    ),
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(title, style: CooText.heading));
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.art,
    required this.title,
    required this.body,
  });
  final Widget art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        art,
        const SizedBox(height: 8),
        Text(title, style: CooText.heading, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            body,
            style: CooText.small.copyWith(color: CooColors.muted),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}

/// The little white pill on cards: "Due by 10 Dec", "Overdue", "✓ Done"…
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.resolved, required this.today});
  final ResolvedStep resolved;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final r = resolved;
    final (String text, Color fg) = switch (r.status) {
      StepStatus.done => ('✓ Done', CooColors.teal),
      StepStatus.overdue => (
        r.end != null
            ? 'Overdue · was due ${formatShort(r.end!, today)}'
            : 'Overdue',
        CooColors.brandDark,
      ),
      StepStatus.catchup => ('Before you joined · done?', CooColors.muted),
      StepStatus.due => (
        r.end != null ? 'Due by ${formatShort(r.end!, today)}' : 'Due now',
        CooColors.ink,
      ),
      StepStatus.upcoming => (
        r.start != null
            ? 'Opens ${relativeDays(r.start!, today)}'
            : 'Coming up',
        CooColors.muted,
      ),
      StepStatus.past => ('Earlier stage', CooColors.muted),
      StepStatus.unavailable => ('Not on your timeline', CooColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: CooColors.white,
        borderRadius: BorderRadius.circular(99),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(text, style: CooText.caption.copyWith(color: fg)),
    );
  }
}

/// A labelled text field.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: CooText.smallBold),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: onChanged,
        style: CooText.body.copyWith(fontWeight: FontWeight.w500, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          helperText: error == null ? helper : null,
          helperStyle: CooText.small.copyWith(color: CooColors.muted),
          errorText: error,
          errorStyle: CooText.small.copyWith(color: CooColors.danger),
        ),
      ),
    ],
  );
}

/// A field that opens the native date picker. Parents never type dates.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.helper,
    this.initial,
  });

  final String label;
  final IsoDate? value;
  final ValueChanged<IsoDate> onChanged;
  final IsoDate first;
  final IsoDate last;
  final IsoDate? initial;
  final String? helper;

  Future<void> _pick(BuildContext context) async {
    var start = value ?? initial ?? first;
    if (start.compareTo(first) < 0) start = first;
    if (start.compareTo(last) > 0) start = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: toLocalDateTime(start),
      firstDate: toLocalDateTime(first),
      lastDate: toLocalDateTime(last),
      helpText: label,
    );
    if (picked != null) onChanged(isoFromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: CooText.smallBold),
      const SizedBox(height: 6),
      Semantics(
        button: true,
        label: '$label, ${value == null ? 'not set' : formatLong(value!)}',
        excludeSemantics: true,
        child: InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(CooRadius.sm),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(CooRadius.sm),
              border: Border.all(color: const Color(0xFFB0B0B0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null ? 'Choose a date' : formatLong(value!),
                    style: CooText.body.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: value == null
                          ? const Color(0xFFA0A0A0)
                          : CooColors.ink,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: CooColors.brand,
                ),
              ],
            ),
          ),
        ),
      ),
      if (helper != null) ...[
        const SizedBox(height: 6),
        Text(helper!, style: CooText.small.copyWith(color: CooColors.muted)),
      ],
    ],
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String yes,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: CooColors.white,
      surfaceTintColor: Colors.transparent,
      title: Text(title, style: CooText.heading),
      content: Text(body, style: CooText.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          style: TextButton.styleFrom(foregroundColor: CooColors.danger),
          child: Text(yes),
        ),
      ],
    ),
  );
  return result ?? false;
}
