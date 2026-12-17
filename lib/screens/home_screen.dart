import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import 'habit_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> habits = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('habits') ?? [];
    setState(() => habits = raw.map(Habit.decode).toList());
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('habits', habits.map((h) => h.encode()).toList());
  }

  void _addHabit() {
    final nameCtrl = TextEditingController();
    final emojiCtrl = TextEditingController(text: '✅');
    int target = 1;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('عادة جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: emojiCtrl, decoration: const InputDecoration(labelText: 'إيموجي')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم العادة')),
              Row(
                children: [
                  const Text('الهدف اليومي: '),
                  DropdownButton<int>(
                    value: target,
                    items: [1, 2, 3, 5, 8, 10]
                        .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                        .toList(),
                    onChanged: (v) => setSt(() => target = v!),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  habits.add(Habit(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    emoji: emojiCtrl.text.trim().isEmpty ? '✅' : emojiCtrl.text.trim(),
                    targetPerDay: target,
                  ));
                });
                _save();
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عاداتي')),
      body: habits.isEmpty
          ? const Center(child: Text('لا توجد عادات بعد — اضغط + للإضافة'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: habits.length,
              itemBuilder: (_, i) {
                final h = habits[i];
                return Card(
                  child: ListTile(
                    leading: Text(h.emoji, style: const TextStyle(fontSize: 28)),
                    title: Text(h.name),
                    subtitle: Text('${h.todayCount}/${h.targetPerDay} اليوم • 🔥 ${h.streak} يوم'),
                    trailing: IconButton(
                      icon: Icon(h.isDoneToday ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: h.isDoneToday ? Colors.green : null, size: 32),
                      onPressed: () {
                        setState(() => h.isDoneToday ? h.decrement() : h.increment());
                        _save();
                      },
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HabitDetail(habit: h)),
                      );
                      setState(() {});
                      _save();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addHabit,
        child: const Icon(Icons.add),
      ),
    );
  }
}
