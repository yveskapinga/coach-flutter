import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/day.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/sync_service.dart';
import 'day_detail_screen.dart';
import 'patterns_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Day> _days = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDays();
  }

  Future<void> _loadDays() async {
    await SyncService.fetchAndCacheDays();
    final days = await DatabaseService.getDays();
    setState(() {
      _days = days;
      _loading = false;
    });
  }

  Future<void> _createDay() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      final res = await ApiService.post('/days', {'date': today});
      final day = Day.fromJson(res['day']);
      await DatabaseService.insertDay(day, synced: true);
      await _loadDays();
      if (mounted) {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => DayDetailScreen(dayId: day.id),
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayDay = _days.where((d) => DateFormat('yyyy-MM-dd').format(d.date) == today).firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: const Color(0xFF38BDF8),
        unselectedItemColor: Colors.white70,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
        onTap: (i) {
          if (i == 1) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PatternsScreen()));
          if (i == 2) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
        },
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDays,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              if (todayDay == null)
                Card(
                  color: const Color(0xFF1E293B),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text('Aucune journée pour aujourd\'hui', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _createDay,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A)),
                          child: const Text('Créer ma journée'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                _DayCard(day: todayDay, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DayDetailScreen(dayId: todayDay.id)))),
              const SizedBox(height: 24),
              const Text('Historique', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
              const SizedBox(height: 8),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                ..._days.where((d) => DateFormat('yyyy-MM-dd').format(d.date) != today).take(5).map((d) => _DayCard(
                  day: d,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DayDetailScreen(dayId: d.id))),
                )),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final Day day;
  final VoidCallback onTap;

  const _DayCard({required this.day, required this.onTap});

  Color _statusColor() {
    switch (day.status) {
      case 'COMPLETED': return Colors.green;
      case 'STARTED': return const Color(0xFF38BDF8);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(DateFormat('EEEE dd MMMM', 'fr_FR').format(day.date), style: const TextStyle(color: Colors.white)),
        subtitle: Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: _statusColor().withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
          child: Text(day.status, style: TextStyle(color: _statusColor(), fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        trailing: Text('${day.completionRate}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
      ),
    );
  }
}
