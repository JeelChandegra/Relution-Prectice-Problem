class Activity {
  final String location;
  final DateTime time;
  final int users;

  Activity(this.location, this.time, this.users);
}
class HeatmapEngine {
  final List<Activity> events = [];

  void addEvent(Activity event) {
    events.add(event);
  }

  Map<String, String> generateHeatmap() {

    final Map<String, int> aggregation = {};

    for (var event in events) {
      final timeBucket =
          "${event.time.year}-${event.time.month}-${event.time.day} ${event.time.hour}:00";

      final key = "${event.location}|$timeBucket";

      aggregation[key] = (aggregation[key] ?? 0) + event.users;
    }

    final Map<String, String> heatmap = {};

    aggregation.forEach((key, totalUsers) {
      heatmap[key] = _getColor(totalUsers);
    });

    return heatmap;
  }

  String _getColor(int users) {
    if (users > 50) return "RED";
    if (users > 30) return "ORANGE";
    if (users > 10) return "YELLOW";
    return "GREEN";
  }
}
void main() {
  final engine = HeatmapEngine();

  engine.addEvent(Activity("Delhi", DateTime.now(), 20));
  engine.addEvent(Activity("Delhi", DateTime.now(), 40));
  engine.addEvent(Activity("Mumbai", DateTime.now(), 15));
  engine.addEvent(Activity("Mumbai", DateTime.now(), 5));

  final heatmap = engine.generateHeatmap();

  heatmap.forEach((key, color) {
    print("$key → $color");
  });
}
