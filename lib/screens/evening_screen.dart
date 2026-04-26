import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';

class EveningScreen extends StatefulWidget {
  final String dayId;
  const EveningScreen({super.key, required this.dayId});

  @override
  State<EveningScreen> createState() => _EveningScreenState();
}

class _EveningScreenState extends State<EveningScreen> {
  final _accomplishments = TextEditingController();
  final _avoidances = TextEditingController();
  final _failureReason = TextEditingController();
  final _lessons = TextEditingController();
  final _rule = TextEditingController();
  bool _loading = false;

  Future<void> _save() async {
    final body = <String, String>{};
    for (final e in [
      ('accomplishments', _accomplishments),
      ('avoidances', _avoidances),
      ('failure_reason', _failureReason),
      ('lessons', _lessons),
      ('rule_for_tomorrow', _rule),
    ]) {
      final v = e.$2.text.trim();
      if (v.length >= 10) body[e.$1] = v;
    }
    setState(() => _loading = true);
    try {
      await ApiService.post('/days/${widget.dayId}/evening', body);
    } catch (_) {
      await SyncService.queueAction('POST', '/days/${widget.dayId}/evening', body);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('🌙 Soir')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _area(_accomplishments, 'Accomplissements'),
          _area(_avoidances, 'Évitements'),
          _area(_failureReason, 'Raison d\'échec (si applicable)'),
          _area(_lessons, 'Leçons apprises'),
          _area(_rule, 'Règle pour demain'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A), padding: const EdgeInsets.symmetric(vertical: 16)),
            child: _loading ? const CircularProgressIndicator() : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Widget _area(TextEditingController c, String l) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      maxLines: 3,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: l,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
