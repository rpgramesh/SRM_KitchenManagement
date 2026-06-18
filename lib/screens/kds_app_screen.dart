import 'package:flutter/material.dart';
import '../models/kds_station.dart';
import 'kds_section_screen.dart';
import 'kds_admin_dashboard_screen.dart';

class KdsAppScreen extends StatefulWidget {
  const KdsAppScreen({super.key});

  @override
  State<KdsAppScreen> createState() => _KdsAppScreenState();
}

class _KdsAppScreenState extends State<KdsAppScreen> {
  int _index = 0;

  final List<Widget> _pages = const [
    // Sections
    KdsSectionScreen(station: KdsStation.grill),
    KdsSectionScreen(station: KdsStation.fryer),
    KdsSectionScreen(station: KdsStation.tandoor),
    KdsSectionScreen(station: KdsStation.prep),
    // Admin
    KdsAdminDashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.outdoor_grill), label: 'Grill'),
          BottomNavigationBarItem(icon: Icon(Icons.rice_bowl), label: 'Fryer'),
          BottomNavigationBarItem(icon: Icon(Icons.local_fire_department), label: 'Tandoor'),
          BottomNavigationBarItem(icon: Icon(Icons.kitchen), label: 'Prep'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Admin'),
        ],
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

