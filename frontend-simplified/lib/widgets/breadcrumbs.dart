import 'package:flutter/material.dart';

class Breadcrumbs extends StatelessWidget {
  final List<BreadcrumbItem> items;

  const Breadcrumbs({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        children: items.expand((item) {
          final isLast = items.last == item;
          return [
            if (items.first != item) ...[
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 8),
            ],
            InkWell(
              onTap: isLast ? null : item.onTap,
              child: Text(
                item.label,
                style: TextStyle(
                  color: isLast ? Colors.black87 : Colors.blue[600],
                  fontWeight: isLast ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ];
        }).toList(),
      ),
    );
  }
}

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
  });
}