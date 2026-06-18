import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart' as app;
import '../models/menu_item.dart';
import '../models/kds_station.dart';
import '../services/firestore_service.dart';
import '../theme/design_tokens.dart';
import '../utils/kds_mappings.dart';

class KdsSectionScreen extends StatefulWidget {
  final KdsStation station;
  const KdsSectionScreen({super.key, required this.station});

  @override
  State<KdsSectionScreen> createState() => _KdsSectionScreenState();
}

class _KdsSectionScreenState extends State<KdsSectionScreen> {
  late FirestoreService _firestoreService;
  late Stream<int> _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _firestoreService = Provider.of<FirestoreService>(context);
    _ticker = Stream.periodic(const Duration(seconds: 1), (i) => i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${kdsStationLabel(widget.station)} Station'),
        backgroundColor: kdsStationColor(widget.station),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<MenuItem>>(
          stream: _firestoreService.getMenuItems(),
          builder: (context, menuSnapshot) {
            if (menuSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final menuItems = menuSnapshot.data ?? [];
            final menuMap = {for (var m in menuItems) m.id: m};

            return StreamBuilder<List<app.Order>>(
              stream: _firestoreService.getOrders(),
              builder: (context, orderSnapshot) {
                if (orderSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final orders = orderSnapshot.data ?? [];

                // Filter orders to those containing items for this station
                final filtered = orders.where((order) {
                  return order.items.any((ci) {
                    final mi = menuMap[ci.id];
                    if (mi == null) return false;
                    return stationForMenuItem(mi) == widget.station;
                  });
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No orders for this station'));
                }

                // Sort by status and time for prioritization
                filtered.sort((a, b) {
                  // New and preparing first
                  int rank(app.OrderStatus s) {
                    switch (s) {
                      case app.OrderStatus.pending:
                        return 0;
                      case app.OrderStatus.preparing:
                        return 1;
                      case app.OrderStatus.readyForPickup:
                        return 2;
                      default:
                        return 3;
                    }
                  }
                  final r = rank(a.status).compareTo(rank(b.status));
                  return r != 0 ? r : a.orderTime.compareTo(b.orderTime);
                });

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.9,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final order = filtered[index];
                    // Compute a station-focused ETA: max prep among relevant items
                    final relevantItems = order.items.where((ci) {
                      final mi = menuMap[ci.id];
                      return mi != null && stationForMenuItem(mi) == widget.station;
                    }).toList();
                    int maxPrepMin = 0;
                    for (final ci in relevantItems) {
                      final mi = menuMap[ci.id];
                      if (mi == null) continue;
                      final est = estimatedPrepMinutesForCategory(mi.category);
                      if (est > maxPrepMin) maxPrepMin = est;
                    }
                    final eta = order.orderTime.add(Duration(minutes: maxPrepMin));

                    return Card(
                      elevation: DesignTokens.elevationSmall,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: _statusColor(order.status), width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Order #${order.id.substring(0, 6)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                _statusChip(order.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(order.customerName, maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            const Text('Items for this station:'),
                            ...relevantItems.take(3).map((ci) => Text('• ${ci.quantity} x ${ci.name}',
                                style: const TextStyle(fontSize: 12))),
                            if (relevantItems.length > 3)
                              Text('+${relevantItems.length - 3} more',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            const Spacer(),
                            StreamBuilder<int>(
                              stream: _ticker,
                              builder: (context, _) {
                                final now = DateTime.now();
                                final remaining = eta.difference(now);
                                final isLate = remaining.isNegative;
                                final label = isLate
                                    ? 'Delayed ${_fmtDuration(remaining.abs())}'
                                    : 'ETA ${_fmtDuration(remaining)}';
                                return Row(
                                  children: [
                                    Icon(isLate ? Icons.warning : Icons.timer,
                                        color: isLate ? Colors.red : Colors.grey),
                                    const SizedBox(width: 6),
                                    Text(label,
                                        style: TextStyle(
                                          color: isLate ? Colors.red : Colors.grey[800],
                                          fontWeight: FontWeight.w600,
                                        )),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Color _statusColor(app.OrderStatus status) {
    switch (status) {
      case app.OrderStatus.pending:
        return Colors.orange;
      case app.OrderStatus.preparing:
        return Colors.blue;
      case app.OrderStatus.readyForPickup:
        return Colors.green;
      case app.OrderStatus.confirmed:
        return Colors.lightBlue;
      case app.OrderStatus.outForDelivery:
        return Colors.purple;
      case app.OrderStatus.delivered:
        return Colors.grey;
      case app.OrderStatus.cancelled:
        return Colors.red;
    }
  }

  Widget _statusChip(app.OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toString().split('.').last,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _fmtDuration(Duration d) {
    final mm = d.inMinutes;
    final ss = d.inSeconds % 60;
    return '${mm}m ${ss}s';
  }
}

