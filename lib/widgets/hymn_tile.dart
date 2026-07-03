import 'package:flutter/material.dart';
import '../models/hymn.dart';

class HymnTile extends StatelessWidget {
  final Hymn hymn;
  final VoidCallback? onTap;

  const HymnTile({super.key, required this.hymn, this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        hymn.title,
        style: textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text('Hymn ${hymn.number}'),
      onTap: onTap,
    );
  }
}
