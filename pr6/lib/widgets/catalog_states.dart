import 'package:flutter/material.dart';

class CatalogLoading extends StatelessWidget {
  const CatalogLoading({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class CatalogEmpty extends StatelessWidget {
  const CatalogEmpty({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.inventory_2_outlined, size: 55, color: Colors.grey),
        SizedBox(height: 12),
        Text(
          'Ничего не найдено',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text('Измените условия фильтрации'),
      ],
    ),
  );
}

class CatalogError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const CatalogError({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off_outlined, size: 52),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Повторить'),
        ),
      ],
    ),
  );
}
