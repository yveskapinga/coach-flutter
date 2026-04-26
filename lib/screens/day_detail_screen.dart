import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/day.dart';
import '../models/day_entry.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import 'morning_screen.dart';
import 'execution_screen.dart';
import 'evening_screen.dart';
import 'gratitude_screen.dart';
import 'score_screen.dart';

class DayDetailScreen extends StatefulWidget {
  final String dayId;
  const DayDetailScreen({super.key, required this.dayId});

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  Day? _day;
  List<DayEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.get('/days/${widget.dayId}');
      _day = Day.fromJson(res['day']);
      _entries = (res['entries'] as List).map((e) => DayEntry.fromJson(e)).toList();
      await DatabaseService.insertDay(_day!, synced: true);
      for (final e in _entries) await DatabaseService.insertEntry(e, synced: true);
    } catch (_) {
      _day = await DatabaseService.getDay(widget.dayId);
      _entries = await DatabaseService.getEntries(widget.dayId);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(backgroundColor: Color(0xFF0F172A), body: Center(child: CircularProgressIndicator()));
    if (_day == null) return const Scaffold(backgroundColor: Color(0xFF0F172A), body: Center(child: Text('Journée non trouvée', style: TextStyle(color: Colors.white))));

    final actions = _entries.where((e) => e.type == 'ACTION').toList();
    final focus = _entries.where((e) => e.type == 'FOCUS').firstOrNull;
    final hasEvening = _entries.any((e) => ['ACCOMPLISHMENT','LESSON','RULE'].contains(e.type));
    final hasGratitude = _entries.any((e) => e.type == 'GRATITUDE');

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Text(DateFormat('dd/MM/yyyy').format(_day!.date)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Chip(label: Text(_day!.status, style: TextStyle(color: _statusColor())), backgroundColor: _statusColor().withOpacity(0.2)),
          const SizedBox(height: 16),
          if (_day!.status == 'CREATED')
            _ActionCard(title: '☀️ Matin', desc: 'Définissez vos actions et votre focus.', btn: 'Configurer', onTap: () => _navigate(const MorningScreen(dayId: ''))),
          if (_day!.status != 'CREATED') ...[
            Card(
              color: const Color(0xFF1E293B),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (focus != null) Text('🎯 Focus: ${focus.rawText}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...actions.map((a) => ListTile(
                      leading: Icon(
                        a.status == 'DONE' ? Icons.check_circle : a.status == 'NOT_DONE' ? Icons.cancel : Icons.radio_button_unchecked,
                        color: a.status == 'DONE' ? Colors.green : a.status == 'NOT_DONE' ? Colors.red : Colors.grey,
                      ),
                      title: Text(a.rawText, style: const TextStyle(color: Colors.white)),
                    )),
                    if (_day!.status == 'STARTED')
                      ElevatedButton(
                        onPressed: () => _navigate(ExecutionScreen(dayId: widget.dayId)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A)),
                        child: const Text('Faire le point'),
                      ),
                  ],
                ),
              ),
            ),
            if (_day!.status == 'COMPLETED') ...[
              _ActionCard(title: '🌙 Soir', desc: hasEvening ? 'Analyse complétée' : 'Faire l\'analyse du soir', btn: hasEvening ? null : 'Analyser', onTap: hasEvening ? null : () => _navigate(EveningScreen(dayId: widget.dayId))),
              _ActionCard(title: '🙏 Gratitude', desc: hasGratitude ? '3 items enregistrés' : 'Ajouter gratitude', btn: hasGratitude ? null : 'Ajouter', onTap: hasGratitude ? null : () => _navigate(GratitudeScreen(dayId: widget.dayId))),
              Card(
                color: const Color(0xFF1E293B),
                child: ListTile(
                  title: const Text('Voir le score', style: TextStyle(color: Colors.white)),
                  trailing: const Icon(Icons.arrow_forward, color: Colors.white70),
                  onTap: () => _navigate(ScoreScreen(dayId: widget.dayId)),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Color _statusColor() {
    switch (_day!.status) {
      case 'COMPLETED': return Colors.green;
      case 'STARTED': return const Color(0xFF38BDF8);
      default: return Colors.grey;
    }
  }

  void _navigate(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)).then((_) => _load());

  Widget _ActionCard({required String title, required String desc, String? btn, VoidCallback? onTap}) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(color: Colors.white70)),
            if (btn != null) ...[
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A)), child: Text(btn)),
            ],
          ],
        ),
      ),
    );
  }
}
