import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
  }

  static Future<void> show(String message) async {
    const androidDetails = AndroidNotificationDetails(
      'main_channel',
      'Main Notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      "Notification",
      message,
      details,
    );
  }
}


class Event {
  final String message;
  final int priority; // 1=HIGH,2=MEDIUM,3=LOW
  int retries;

  Event(this.message, this.priority, {this.retries = 3});
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NotificationPage(),
    );
  }
}


class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Event> _queue = [];

  int _priority = 2;
  bool _processing = false;


  void _addToQueue() {
    if (_controller.text.trim().isEmpty) return;

    _queue.add(Event(_controller.text.trim(), _priority));
    _controller.clear();
    setState(() {});
  }


  Future<void> _processEvent(Event event) async {
    while (event.retries > 0) {
      try {
        await NotificationService.show(event.message);
        print(" Notification sent: ${event.message}");
        return;
      } catch (e) {
        event.retries--;
        print(" Retry failed. Remaining: ${event.retries}");
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    // Fallback
    print("📧 FALLBACK: Send EMAIL for -> ${event.message}");
  }


  Future<void> _triggerAll() async {
    if (_queue.isEmpty || _processing) return;

    setState(() => _processing = true);

    // Priority Queue: HIGH → MEDIUM → LOW
    _queue.sort((a, b) => a.priority.compareTo(b.priority));

    for (final event in List<Event>.from(_queue)) {
      await _processEvent(event);
      _queue.remove(event);
      setState(() {});
      await Future.delayed(const Duration(seconds: 3));



    }

    setState(() => _processing = false);
  }

  String _label(int p) => p == 1 ? "HIGH" : p == 2 ? "MEDIUM" : "LOW";


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Event-Driven Notification Engine"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButton<int>(
              value: _priority,
              items: const [
                DropdownMenuItem(value: 1, child: Text("HIGH")),
                DropdownMenuItem(value: 2, child: Text("MEDIUM")),
                DropdownMenuItem(value: 3, child: Text("LOW")),
              ],
              onChanged: (v) => setState(() => _priority = v!),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addToQueue,
                    child: const Text("Add to Queue"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _triggerAll,
                    child: _processing
                        ? const Text("Processing...")
                        : const Text("Trigger All"),
                  ),
                ),
              ],
            ),

            const Divider(height: 30),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Queue (${_queue.length})",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            Expanded(
              child: _queue.isEmpty
                  ? const Center(child: Text("Queue empty"))
                  : ListView.builder(
                itemCount: _queue.length,
                itemBuilder: (_, i) {
                  final e = _queue[i];
                  return ListTile(
                    title: Text(e.message),
                    trailing: Text(_label(e.priority)),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
