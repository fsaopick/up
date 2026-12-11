import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../auth/auth_notifier.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final title = TextEditingController();
  DateTime selected = DateTime.now();
  List<Map<String, dynamic>> events = [];
  String get key =>
      'volt_calendar_${context.read<AuthNotifier>().user?.id ?? 0}';
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(
      () => events = (jsonDecode(p.getString(key) ?? '[]') as List)
          .map((x) => Map<String, dynamic>.from(x))
          .toList(),
    );
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(events));
  }

  Future<void> _add() async {
    title.clear();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Новое событие'),
        content: TextField(
          controller: title,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Название',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (ok == true && title.text.trim().isNotEmpty) {
      setState(
        () => events.add({
          'date': selected.toIso8601String(),
          'title': title.text.trim(),
        }),
      );
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayEvents = events
        .where(
          (e) =>
              DateTime.tryParse('${e['date']}')?.year == selected.year &&
              DateTime.tryParse('${e['date']}')?.month == selected.month &&
              DateTime.tryParse('${e['date']}')?.day == selected.day,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Мой календарь')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CalendarDatePicker(
                  initialDate: selected,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  onDateChanged: (d) => setState(() => selected = d),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'События на ${selected.day}.${selected.month}.${selected.year}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: dayEvents.isEmpty
                      ? const Center(child: Text('На этот день событий нет'))
                      : ListView(
                          children: dayEvents
                              .map(
                                (e) => Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.event),
                                    title: Text('${e['title']}'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () {
                                        setState(() => events.remove(e));
                                        _save();
                                      },
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
