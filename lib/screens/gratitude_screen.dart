import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';

class GratitudeScreen extends StatefulWidget {
  final String dayId;
  const GratitudeScreen({super.key, required this.dayId});

  @override
  State<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends State<GratitudeScreen> {
  final _items = [TextEditingController(), TextEditingController(), TextEditingController()];
  bool _loading = false;

  Future<void> _save() async {
    final items = _items.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    if (items.length != 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exactement 3 items requis')));
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService.post('/days/${widget.dayId}/gratitude', {'items': items});
    } catch (_) {
      await SyncService.queueAction('POST', '/days/${widget.dayId}/gratitude', {'items': items});
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, title: const Text('🙏 Gratitude')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Notez 3 choses pour lesquelles vous êtes reconnaissant.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          ..._items.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: e.value,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Item ${e.key + 1}',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          )),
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
}
