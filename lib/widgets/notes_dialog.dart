import 'package:flutter/material.dart';

import '../l10n/localization.dart';
class NotesDialog extends StatefulWidget {
  final String notes;
  final Future<void> Function(String) onSave;

  const NotesDialog({super.key, required this.notes, required this.onSave});

  @override
  State<NotesDialog> createState() => _NotesDialogState();
}

class _NotesDialogState extends State<NotesDialog> {
  late String draft = widget.notes;
  bool saving = false;
  bool failed = false;

  Future<void> save() async {
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      await widget.onSave(draft.trim());
      if (mounted) Navigator.pop(context);
    } catch (_) {
      //keep the draft so the user can try again
      if (!mounted) return;
      setState(() {
        saving = false;
        if (!mounted) return;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(context.l10n.notes),
        content: TextFormField(
          initialValue: draft,
          autofocus: true,
          readOnly: saving,
          minLines: 3,
          maxLines: 6,
          onChanged: (value) => draft = value,
          decoration: InputDecoration(
            hintText: context.l10n.noteHint,
            errorText: failed ? context.l10n.noteError : null,
            errorMaxLines: 3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: saving ? null : save,
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}
