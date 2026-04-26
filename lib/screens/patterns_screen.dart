import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PatternsScreen extends StatefulWidget {
  const PatternsScreen({super.key});

  @override
  State<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends State<PatternsScreen> {
  Map<String, dynamic>? _patterns;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.get('/patterns');
      _patterns = res['patterns'];
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = _patterns ?? {};
    final topConcepts = (p['top_concepts'] as List<dynamic>?) ?? [];
    final failures = (p['common_failure_reasons'] as List<dynamic>?) ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('📊 Tendances')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(child: _StatCard(label: 'Moyenne', value: '${p['avg_completion'] ?? 0}%')),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'Jours', value: '${p['days_count'] ?? 0}')),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Top concepts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
                ...topConcepts.map((c) => ListTile(
                  title: Text(c['label'] ?? '', style: const TextStyle(color: Colors.white)),
                  trailing: Text('${c['count']}x', style: const TextStyle(color: Colors.white70)),
                )),
                const SizedBox(height: 16),
                const Text('Freins récurrents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                ...failures.map((c) => ListTile(
                  title: Text(c['label'] ?? '', style: const TextStyle(color: Colors.white)),
                  trailing: Text('${c['count']}x', style: const TextStyle(color: Colors.white70)),
                )),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E293B),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
