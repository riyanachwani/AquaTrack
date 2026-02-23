import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// The kind of value a Settings row edits.
enum UpdateField { gender, time, number }

/// Dialog for editing one profile value from Settings.
///
/// It starts from the current value, validates what the user types and only
/// closes once [onSave] has finished, so errors are shown in place.
class UpdateDialog extends StatefulWidget {
  final String fieldName;
  final UpdateField type;
  final String initialValue;
  final String? unit;
  final String? Function(String?)? validator;
  final bool allowDecimal;
  final Future<void> Function(String) onSave;

  const UpdateDialog({
    super.key,
    required this.fieldName,
    required this.type,
    required this.initialValue,
    required this.onSave,
    this.unit,
    this.validator,
    this.allowDecimal = false,
  });

  static const genders = ['Female', 'Male', 'Other'];

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;
  String? _gender;
  int _hour = 6;
  int _minute = 30;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialValue);
    if (UpdateDialog.genders.contains(widget.initialValue)) {
      _gender = widget.initialValue;
    }
    final parts = widget.initialValue.split(':');
    if (widget.type == UpdateField.time && parts.length == 2) {
      _hour = int.tryParse(parts[0])?.clamp(0, 23) ?? _hour;
      _minute = int.tryParse(parts[1])?.clamp(0, 59) ?? _minute;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String? get _value {
    switch (widget.type) {
      case UpdateField.gender:
        return _gender;
      case UpdateField.time:
        return '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';
      case UpdateField.number:
        return _textController.text.trim();
    }
  }

  Future<void> _save() async {
    if (widget.type == UpdateField.number &&
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final value = _value;
    if (value == null || value.isEmpty) {
      setState(() => _error = 'Please choose a value');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(value);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      log('Error updating ${widget.fieldName}: $e');
      if (mounted) {
        setState(() {
          _saving = false;
          _error = "Couldn't save. Check your connection and try again.";
        });
      }
    }
  }

  Widget _picker(int count, int selected, ValueChanged<int> onChanged) {
    return Expanded(
      child: SizedBox(
        height: 150,
        child: CupertinoPicker(
          scrollController: FixedExtentScrollController(initialItem: selected),
          itemExtent: 44,
          onSelectedItemChanged: onChanged,
          children: List.generate(
            count,
            (i) => Center(
              child: Text(i.toString().padLeft(2, '0'),
                  style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    switch (widget.type) {
      case UpdateField.gender:
        return DropdownButtonFormField<String>(
          value: _gender,
          hint: const Text('Select gender'),
          items: UpdateDialog.genders
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: (v) => setState(() => _gender = v),
        );
      case UpdateField.time:
        return Row(
          children: [
            _picker(24, _hour, (v) => _hour = v),
            Text(':', style: Theme.of(context).textTheme.headlineSmall),
            _picker(60, _minute, (v) => _minute = v),
          ],
        );
      case UpdateField.number:
        return Form(
          key: _formKey,
          child: TextFormField(
            controller: _textController,
            autofocus: true,
            keyboardType:
                TextInputType.numberWithOptions(decimal: widget.allowDecimal),
            validator: widget.validator,
            decoration: InputDecoration(
              hintText: 'Enter new ${widget.fieldName.toLowerCase()}',
              suffixText: widget.unit,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update ${widget.fieldName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _content(),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}
