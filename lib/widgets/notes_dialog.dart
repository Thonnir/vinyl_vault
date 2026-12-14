import 'package:flutter/material.dart';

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
        title: const Text('Poznámky'),
        content: TextFormField(
          initialValue: draft,
          autofocus: true,
          readOnly: saving,
          minLines: 3,
          maxLines: 6,
          onChanged: (value) => draft = value,
          decoration: InputDecoration(
            hintText: 'Napíšte poznámku…',
            errorText: failed ? 'Poznámky sa nepodarilo uložiť.' : null,
            errorMaxLines: 3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Zrušiť'),
          ),
          FilledButton(
            onPressed: saving ? null : save,
            child: const Text('Uložiť'),
          ),
        ],
      ),
    );
  }
}
