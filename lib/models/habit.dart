import 'dart:convert';

class Habit {
  String id;
  String name;
  String emoji;
  int targetPerDay;
  Map<String, int> progress;

  Habit({
    required this.id,
    required this.name,
    this.emoji = '✅',
    this.targetPerDay = 1,
    Map<String, int>? progress,
  }) : progress = progress ?? {};

  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  int get todayCount => progress[todayKey] ?? 0;
  bool get isDoneToday => todayCount >= targetPerDay;

  void increment() {
    progress[todayKey] = (progress[todayKey] ?? 0) + 1;
  }

  void decrement() {
    final c = todayCount;
    if (c > 0) progress[todayKey] = c - 1;
  }

  int get streak {
    int s = 0;
    DateTime d = DateTime.now();
    while (true) {
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      if ((progress[key] ?? 0) >= targetPerDay) {
        s++;
        d = d.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return s;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'targetPerDay': targetPerDay,
        'progress': progress,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'],
        name: j['name'],
        emoji: j['emoji'] ?? '✅',
        targetPerDay: j['targetPerDay'] ?? 1,
        progress: Map<String, int>.from(j['progress'] ?? {}),
      );

  String encode() => jsonEncode(toJson());
  static Habit decode(String s) => Habit.fromJson(jsonDecode(s));
}
