import 'package:flutter/material.dart';
import '../models/day_entry.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';

class ExecutionScreen extends StatefulWidget {
  final String dayId;
  const ExecutionScreen({super.key, required this.dayId});

  @override
  State<ExecutionScreen> createState() => _ExecutionScreenState();
}

class _ExecutionScreenState extends State<ExecutionScreen> {
  List<DayEntry> _actions = [];
  final Map<String, String> _statuses = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.get('/days/${widget.dayId}');
      _actions = (res['entries'] as List).map((e) => DayEntry.fromJson(e)).where((e) => e.type == 'ACTION').toList();
      for (final a in _actions) _statuses[a.id] = a.status ?? 'PENDING';
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final updates = _actions.map((a) => {'id': a.id, 'status': _statuses[a.id] ?? 'PENDING'}).toList();
    try {
      await ApiService.patch('/days/${widget.dayId}/execution', {'actions': updates});
    } catch (_) {
      await SyncService.queueAction('PATCH', '/days/${widget.dayId}/execution', {'actions': updates});
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('⚡ Exécution')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._actions.map((a) => Card(
                  color: const Color(0xFF1E293B),
                  child: ListTile(
                    title: Text(a.rawText, style: const TextStyle(color: Colors.white)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.check_circle, color: _statuses[a.id] == 'DONE' ? Colors.green : Colors.grey),
                          onPressed: () => setState(() => _statuses[a.id] = 'DONE'),
                        ),
                        IconButton(
                          icon: Icon(Icons.cancel, color: _statuses[a.id] == 'NOT_DONE' ? Colors.red : Colors.grey),
                          onPressed: () => setState(() => _statuses[a.id] = 'NOT_DONE'),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A), padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
    );
  }
}
