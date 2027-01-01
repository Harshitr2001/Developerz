import 'package:developerz/theme.dart';
import 'package:flutter/material.dart';

/// Skills or technologies, shown as small labels.
class TagList extends StatelessWidget {
  final List<String> tags;
  final WrapAlignment alignment;

  const TagList({super.key, required this.tags, this.alignment = WrapAlignment.start});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: alignment,
    children: [
      for (final tag in tags)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.tealSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tag,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.tealInk,
            ),
          ),
        ),
    ],
  );
}

/// Edits a list of tags. A comma or the keyboard's done key adds the typed one.
class TagInput extends StatefulWidget {
  final String label;
  final List<String> tags;
  final ValueChanged<List<String>> onChanged;

  /// Offered as one-tap additions below the field.
  final List<String> suggestions;

  const TagInput({
    super.key,
    required this.label,
    required this.tags,
    required this.onChanged,
    this.suggestions = const [],
  });

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  static const _maxSuggestions = 6;

  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Typed text is kept as a tag when the person moves on without confirming it.
    _focus.addListener(() {
      if (!_focus.hasFocus) _add(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool _has(String tag) => widget.tags.any((item) => item.toLowerCase() == tag.toLowerCase());

  void _add(String value) {
    final tag = value.trim();
    _controller.clear();
    if (tag.isNotEmpty && !_has(tag)) widget.onChanged([...widget.tags, tag]);
  }

  void _onTyped(String value) {
    final parts = value.split(',');
    if (parts.length == 1) return;
    _add(parts.first);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions.where((tag) => !_has(tag)).take(_maxSuggestions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focus,
          maxLength: 30,
          onChanged: _onTyped,
          onSubmitted: (value) {
            _add(value);
            _focus.requestFocus();
          },
          decoration: InputDecoration(
            labelText: widget.label,
            helperText: 'Separate with commas',
            counterText: '',
          ),
        ),
        if (widget.tags.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [
              for (final tag in widget.tags)
                InputChip(
                  label: Text(tag),
                  deleteButtonTooltipMessage: 'Remove $tag',
                  onDeleted: () =>
                      widget.onChanged(widget.tags.where((item) => item != tag).toList()),
                ),
            ],
          ),
        if (suggestions.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [
              for (final tag in suggestions)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  tooltip: 'Add $tag',
                  label: Text(tag),
                  onPressed: () => _add(tag),
                ),
            ],
          ),
      ],
    );
  }
}
