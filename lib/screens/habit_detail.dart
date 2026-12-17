import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitDetail extends StatelessWidget {
  final Habit habit;
  const HabitDetail({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final sorted = habit.progress.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Scaffold(
      appBar: AppBar(title: Text('${habit.emoji} ${habit.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('🔥 ${habit.streak} يوم متتالي', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 8),
                  Text('الهدف: ${habit.targetPerDay} في اليوم'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('السجل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...sorted.map((e) => ListTile(
                leading: const Icon(Icons.calendar_today, size: 18),
                title: Text(e.key),
                trailing: Text('${e.value}/${habit.targetPerDay}'),
              )),
        ],
      ),
    );
  }
}
