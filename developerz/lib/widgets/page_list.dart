import 'dart:math';

import 'package:flutter/material.dart';

/// A scrolling list that stays readable on wide screens.
class PageList extends StatelessWidget {
  static const _maxWidth = 640.0;

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  const PageList({super.key, required this.children, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final list = LayoutBuilder(
      builder: (context, constraints) => ListView.separated(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.symmetric(
          horizontal: max(16, (constraints.maxWidth - _maxWidth) / 2),
          vertical: 20,
        ),
        itemCount: children.length,
        itemBuilder: (_, index) => children[index],
        separatorBuilder: (_, _) => const SizedBox(height: 16),
      ),
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}
