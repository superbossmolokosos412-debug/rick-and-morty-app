import 'package:flutter/material.dart';

final class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (
        BuildContext context,
        TextEditingValue value,
        Widget? child,
      ) {
        final hasText = value.text.isNotEmpty;
        return TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: 'Поиск по имени...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: hasText
                  ? IconButton(
                      key: const ValueKey<String>('clear_search_button'),
                      onPressed: onClear,
                      tooltip: 'Очистить поиск',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    )
                  : const SizedBox.shrink(
                      key: ValueKey<String>('empty_suffix'),
                    ),
            ),
          ),
        );
      },
    );
  }
}
