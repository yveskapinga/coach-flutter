import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';

class MorningScreen extends StatefulWidget {
  final String dayId;
  const MorningScreen({super.key, required this.dayId});

  @override
  State<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends State<MorningScreen> {
  final _actions = [TextEditingController(text: 'Faire du sport'), TextEditingController(text: 'Coder API'), TextEditingController()];
  final _focus = TextEditingController(text: 'Discipline');
  bool _loading = false;

  Future<void> _save() async {
    final actions = _actions.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    if (actions.isEmpty || actions.length > 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('1 à 3 actions requises')));
      return;
    }
    if (_focus.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Focus requis')));
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService.post('/days/${widget.dayId}/morning', {
        'actions': actions,
        'focus': _focus.text.trim(),
      });
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      await SyncService.queueAction('POST', '/days/${widget.dayId}/morning', {
        'actions': actions,
        'focus': _focus.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enregistré localement (sync en arrière-plan)')));
        Navigator.of(context).pop();
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('☀️ Matin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Actions (1-3)', style: TextStyle(color: Colors.white70)),
          ..._actions.map((c) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(controller: c, style: const TextStyle(color: Colors.white), decoration: _dec('Action')),
          )),
          const SizedBox(height: 8),
          TextField(controller: _focus, style: const TextStyle(color: Colors.white), decoration: _dec('Focus du jour')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A), padding: const EdgeInsets.symmetric(vertical: 16)),
            child: _loading ? const CircularProgressIndicator() : const Text('Valider'),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String l) => InputDecoration(labelText: l, labelStyle: const TextStyle(color: Colors.white70), filled: true, fillColor: const Color(0xFF1E293B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));
}
