// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:findit_client/findit_client.dart';

import '../theme/findit_theme.dart';

/// Displays a single campus lost or found item report with status actions.
class ItemCard extends StatefulWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.isRecovering,
    required this.isDeleting,
    required this.onMarkRecovered,
    required this.onDelete,
  });

  final LostFoundItem item;
  final bool isRecovering;
  final bool isDeleting;
  final VoidCallback? onMarkRecovered;
  final VoidCallback? onDelete;

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final item = widget.item;
    final isLost = item.reportType == 'lost';
    final isRecovered = item.status == 'recovered';
    final accentColor = isLost ? palette.lostAccent : palette.foundAccent;
    final busy = widget.isRecovering || widget.isDeleting;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered && !busy
                ? accentColor.withValues(alpha: 0.55)
                : palette.border,
          ),
          boxShadow: _isHovered
              ? <BoxShadow>[
                  BoxShadow(
                    color: palette.ink.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : <BoxShadow>[
                  BoxShadow(
                    color: palette.ink.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isRecovered
                        ? accentColor.withValues(alpha: 0.42)
                        : accentColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(23, 16, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _StatusBadge(
                                label: isLost ? 'LOST' : 'FOUND',
                                backgroundColor: isLost
                                    ? palette.lostBg
                                    : palette.foundBg,
                                borderColor: isLost
                                    ? palette.lostBorder
                                    : palette.foundBorder,
                                foregroundColor: isLost
                                    ? palette.lostFg
                                    : palette.foundFg,
                              ),
                              _StatusBadge(
                                label: isRecovered ? 'RECOVERED' : 'OPEN',
                                backgroundColor: isRecovered
                                    ? palette.recoveredBg
                                    : palette.openBg,
                                borderColor: isRecovered
                                    ? palette.recoveredBorder
                                    : palette.openBorder,
                                foregroundColor: isRecovered
                                    ? palette.recoveredFg
                                    : palette.openFg,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: 'Delete item',
                          child: IconButton(
                            onPressed: busy ? null : widget.onDelete,
                            visualDensity: VisualDensity.compact,
                            iconSize: 20,
                            style: IconButton.styleFrom(
                              foregroundColor: palette.inkMuted,
                              hoverColor: palette.lostBg,
                            ),
                            icon: widget.isDeleting
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: palette.inkMuted,
                                    ),
                                  )
                                : const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SelectableText(
                      item.title,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        color: isRecovered
                            ? palette.ink.withValues(alpha: 0.78)
                            : palette.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      item.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.ink.withValues(
                          alpha: isRecovered ? 0.72 : 0.9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: palette.divider),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        _MetaDatum(
                          icon: Icons.location_on_outlined,
                          label: item.location,
                        ),
                        _MetaDatum(
                          icon: Icons.contact_mail_outlined,
                          label: item.contactInfo,
                        ),
                        _MetaDatum(
                          icon: Icons.schedule_rounded,
                          label:
                              'Reported ${formatItemTimestamp(item.createdAt)}',
                        ),
                        if (isRecovered && item.recoveredAt != null)
                          _MetaDatum(
                            icon: Icons.verified_outlined,
                            label:
                                'Recovered ${formatItemTimestamp(item.recoveredAt!)}',
                            color: palette.recoveredFg,
                          ),
                      ],
                    ),
                    if (!isRecovered) ...[
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: busy ? null : widget.onMarkRecovered,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.recoveredFg,
                            backgroundColor: palette.recoveredBg.withValues(
                              alpha: 0.65,
                            ),
                            side: BorderSide(
                              color: palette.recoveredBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: widget.isRecovering
                              ? SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: palette.recoveredFg,
                                  ),
                                )
                              : const Icon(
                                  Icons.task_alt_rounded,
                                  size: 18,
                                ),
                          label: Text(
                            widget.isRecovering
                                ? 'Updating...'
                                : 'Mark as Recovered',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: palette.recoveredFg,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          height: 1.1,
        ),
      ),
    );
  }
}

class _MetaDatum extends StatelessWidget {
  const _MetaDatum({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final resolvedColor = color ?? palette.inkMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 15, color: resolvedColor),
        const SizedBox(width: 5),
        Flexible(
          child: SelectableText(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: resolvedColor,
              fontWeight: color == null ? FontWeight.w500 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
