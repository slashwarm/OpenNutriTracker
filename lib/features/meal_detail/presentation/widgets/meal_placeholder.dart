import 'package:flutter/material.dart';

class MealPlaceholder extends StatelessWidget {
  final double? iconSize;
  const MealPlaceholder({super.key, this.iconSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer),
      child: Center(
        child: Icon(
          Icons.restaurant_outlined,
          size: iconSize ?? 48,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
