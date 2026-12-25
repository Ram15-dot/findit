// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:findit_client/findit_client.dart';

import '../client.dart';
import '../theme/findit_theme.dart';

/// Modal form dialog for submitting a new lost or found item report.
class ReportItemDialog extends StatefulWidget {
  const ReportItemDialog({super.key, required this.initialReportType});

  final String initialReportType;

  @override
  State<ReportItemDialog> createState() => _ReportItemDialogState();
}

class _ReportItemDialogState extends State<ReportItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactInfoController = TextEditingController();

  late String _reportType = widget.initialReportType == 'found'
      ? 'found'
      : 'lost';
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactInfoController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final newItem = LostFoundItem(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        reportType: _reportType,
        location: _locationController.text.trim(),
        contactInfo: _contactInfoController.text.trim(),
        status: 'open',
        createdAt: DateTime.now().toUtc(),
      );

      await client.item.createItem(newItem);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = formatErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isLost = _reportType == 'lost';
    final accentColor = isLost ? palette.lostAccent : palette.foundAccent;

    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isLost
                                  ? 'Report a Lost Item'
                                  : 'Report a Found Item',
                              style: textTheme.headlineSmall?.copyWith(
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLost
                                  ? 'Share enough detail so whoever finds it can reach you.'
                                  : 'Help reunite this item with its owner on campus.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'REPORT TYPE',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const <ButtonSegment<String>>[
                      ButtonSegment<String>(
                        value: 'lost',
                        label: Text('Lost Item'),
                        icon: Icon(Icons.search_off_rounded, size: 18),
                      ),
                      ButtonSegment<String>(
                        value: 'found',
                        label: Text('Found Item'),
                        icon: Icon(Icons.inventory_2_outlined, size: 18),
                      ),
                    ],
                    selected: <String>{_reportType},
                    onSelectionChanged: _isSubmitting
                        ? null
                        : (selection) {
                            if (selection.isEmpty) return;
                            setState(() => _reportType = selection.first);
                          },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return isLost ? palette.lostBg : palette.foundBg;
                        }
                        return palette.surface;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return isLost ? palette.lostFg : palette.foundFg;
                        }
                        return palette.inkMuted;
                      }),
                      side: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return BorderSide(
                            color: isLost
                                ? palette.lostBorder
                                : palette.foundBorder,
                          );
                        }
                        return BorderSide(color: palette.border);
                      }),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _titleController,
                    enabled: !_isSubmitting,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Blue hydroflask with hiking stickers',
                    ),
                    validator: (value) => _validateRequired(value, 'Title'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !_isSubmitting,
                    minLines: 3,
                    maxLines: 5,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText:
                          'Include color, brand, identifying marks, or contents.',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'Description'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _locationController,
                    enabled: !_isSubmitting,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      hintText: 'e.g. Main Library, 2nd floor study tables',
                      prefixIcon: Icon(Icons.location_on_outlined, size: 19),
                    ),
                    validator: (value) => _validateRequired(value, 'Location'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _contactInfoController,
                    enabled: !_isSubmitting,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Contact Info',
                      hintText: 'e.g. student@campus.edu or front desk room',
                      prefixIcon: Icon(Icons.contact_mail_outlined, size: 19),
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'Contact info'),
                  ),
                  if (_submitError != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.lostBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.lostBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: palette.lostFg,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _submitError!,
                              style: textTheme.bodySmall?.copyWith(
                                color: palette.lostFg,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: palette.onAccent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: _isSubmitting
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: palette.onAccent,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 17),
                        label: Text(
                          _isSubmitting
                              ? 'Submitting...'
                              : isLost
                              ? 'Submit Lost Item'
                              : 'Submit Found Item',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
