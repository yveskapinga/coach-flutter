import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ScoreScreen extends StatefulWidget {
  final String dayId;
  const ScoreScreen({super.key, required this.dayId});

  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  Map<String, dynamic>? _score;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.get('/days/${widget.dayId}/score');
      _score = res['score'];
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(backgroundColor: Color(0xFF0F172A), body: Center(child: CircularProgressIndicator()));
    final s = _score ?? {};
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('Score')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF38BDF8), width: 8)),
              child: Center(child: Text('${s['score'] ?? 0}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)))),
            ),
            const SizedBox(height: 24),
            _ScoreTile(label: 'Actions faites', value: '${s['completion_rate'] ?? 0}%'),
            _ScoreTile(label: 'Ratio', value: '${s['actions_done'] ?? 0}/${s['actions_total'] ?? 0}'),
            _ScoreTile(label: 'Soir', value: (s['has_evening'] ?? false) ? '✅' : '❌'),
            _ScoreTile(label: 'Gratitude', value: (s['has_gratitude'] ?? false) ? '✅' : '❌'),
          ],
        ),
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  final String label;
  final String value;
  const _ScoreTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label, style: const TextStyle(color: Colors.white)),
        trailing: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
      ),
    );
  }
}
