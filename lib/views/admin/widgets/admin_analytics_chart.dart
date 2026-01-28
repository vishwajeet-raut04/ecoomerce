import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class AdminAnalyticsChart extends StatelessWidget {
  AdminAnalyticsChart({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  static const List<String> statuses = [
    "Placed",
    "Packed",
    "Shipped",
    "Delivered",
    "Cancelled",
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final Map<String, int> counts = orders.adminStatusCount;

      // ---------- EMPTY STATE ----------
      if (counts.values.every((v) => v == 0)) {
        return _emptyState(theme);
      }

      final int maxValue = counts.values.fold<int>(1, (a, b) => a > b ? a : b);

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Order Analytics",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // ---------- BAR CHART ----------
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: statuses.map((status) {
                final int count = counts[status] ?? 0;
                final double heightFactor = count / maxValue;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      count.toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 28,
                      height: 120 * heightFactor,
                      decoration: BoxDecoration(
                        color: _colorForStatus(status, cs),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 48,
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

  // ================= EMPTY STATE =================
  Widget _emptyState(ThemeData theme) {
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.bar_chart,
            size: 48,
            color: cs.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            "No analytics data",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS COLORS (THEME SAFE) =================
  Color _colorForStatus(String status, ColorScheme cs) {
    switch (status) {
      case "Placed":
        return cs.primary;
      case "Packed":
        return Colors.orange;
      case "Shipped":
        return cs.secondary;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return cs.error;
      default:
        return cs.outline;
    }
  }
}
