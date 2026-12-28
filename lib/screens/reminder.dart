import 'package:flutter/material.dart';

import '../services/notification_service.dart';

// Екран за поставување на дневниот потсетник и тестирање на нотификациите.
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final NotificationService _notifications = NotificationService.instance;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _loadTime();
  }

  Future<void> _loadTime() async {
    final time = await _notifications.getReminderTime();
    if (!mounted) return;
    setState(() {
      _time = time;
    });
  }

  String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _changeTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? NotificationService.defaultTime,
      helpText: 'Избери време за потсетникот',
    );
    if (picked == null || !mounted) return;

    await _notifications.scheduleDailyReminder(picked);
    if (!mounted) return;
    setState(() {
      _time = picked;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Потсетникот е поставен за ${_format(picked)}')),
    );
  }

  Future<void> _sendTest() async {
    await _notifications.showNow(
      title: 'Рецепт на денот 🍽️',
      body: 'Ова е тест нотификација. Допри за да видиш рандом рецепт!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final token = _notifications.fcmToken;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text('Потсетник'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.alarm, size: 56, color: Colors.deepOrange),
                  const SizedBox(height: 12),
                  const Text(
                    'Дневен потсетник',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _time == null ? '--:--' : _format(_time!),
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Секој ден во ова време ќе добиеш нотификација да ја отвориш апликацијата и да го видиш рандом рецептот на денот.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _changeTime,
                      icon: const Icon(Icons.schedule),
                      label: const Text('Промени време'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _sendTest,
            icon: const Icon(Icons.notifications_active),
            label: const Text('Испрати тест нотификација'),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.local_fire_department, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        'Firebase Cloud Messaging',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    token == null
                        ? 'FCM токенот сè уште не е достапен.'
                        : 'FCM токен на уредот (за тест push порака од Firebase конзолата):',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  if (token != null) ...[
                    const SizedBox(height: 6),
                    SelectableText(
                      token,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
