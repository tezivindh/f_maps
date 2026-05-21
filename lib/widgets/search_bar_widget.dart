import 'package:flutter/material.dart';

class SearchBarWidget extends StatefulWidget {
  final Function(String) onChanged;
  final VoidCallback onClear;
  final String textValue;

  const SearchBarWidget({
    super.key,
    required this.onChanged,
    required this.onClear,
    this.textValue = '',
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _controller;

  bool _hasText = false;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.textValue,
    );

    _hasText = widget.textValue.isNotEmpty;
  }

  @override
  void didUpdateWidget(
    covariant SearchBarWidget oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (widget.textValue != oldWidget.textValue &&
        widget.textValue != _controller.text) {
      _controller.text = widget.textValue;

      _controller.selection =
          TextSelection.fromPosition(
        TextPosition(
          offset: _controller.text.length,
        ),
      );

      setState(() {
        _hasText =
            widget.textValue.isNotEmpty;
      });
    }
  }

  void _clear() {
    _controller.clear();

    setState(() {
      _hasText = false;
    });

    widget.onClear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius:
          BorderRadius.circular(12),
      child: TextField(
        controller: _controller,
        onChanged: (value) {
          setState(() {
            _hasText =
                value.isNotEmpty;
          });

          widget.onChanged(value);
        },
        decoration: InputDecoration(
          hintText:
              'Search for a place',

          prefixIcon: const Icon(
            Icons.search,
          ),

          suffixIcon: _hasText
              ? IconButton(
                  onPressed: _clear,
                  icon: const Icon(
                    Icons.clear,
                  ),
                )
              : null,

          filled: true,
          fillColor: Colors.white,

          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
                    12),
            borderSide:
                BorderSide.none,
          ),

          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
                    12),
            borderSide:
                BorderSide.none,
          ),

          focusedBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
                    12),
            borderSide:
                BorderSide.none,
          ),

          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}