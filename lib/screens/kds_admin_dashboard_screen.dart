import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart' as app;
import '../services/firestore_service.dart';

class KdsAdminDashboardScreen extends StatelessWidget {
  const KdsAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('KDS Admin Dashboard'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<app.Order>>(
        stream: firestore.getOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data ?? [];
          final pending = orders.where((o) => o.status == app.OrderStatus.pending).length;
          final preparing = orders.where((o) => o.status == app.OrderStatus.preparing).length;
          final ready = orders.where((o) => o.status == app.OrderStatus.readyForPickup).length;
          final delivered = orders.where((o) => o.status == app.OrderStatus.delivered).length;

          // Delay detection: preparing older than 15 minutes
          final now = DateTime.now();
          final delayed = orders.where((o) => o.status == app.OrderStatus.preparing && now.difference(o.orderTime).inMinutes > 15).toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _metricCard('Pending', pending, Colors.orange),
                    _metricCard('Preparing', preparing, Colors.blue),
                    _metricCard('Ready', ready, Colors.green),
                    _metricCard('Delivered', delivered, Colors.grey),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (delayed.isEmpty)
                  const Text('No delays detected')
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: delayed.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final o = delayed[index];
                        final mins = now.difference(o.orderTime).inMinutes;
                        return Card(
                          color: Colors.red.withOpacity(0.08),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: ListTile(
                            title: Text('Order #${o.id.substring(0, 6)} delayed'),
                            subtitle: Text('${o.customerName} • ${mins}m since ordered'),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              onPressed: () {
                                // Placeholder for manual routing or escalation
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Escalation sent to kitchen lead')),
                                );
                              },
                              child: const Text('Escalate'),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _metricCard(String title, int value, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

