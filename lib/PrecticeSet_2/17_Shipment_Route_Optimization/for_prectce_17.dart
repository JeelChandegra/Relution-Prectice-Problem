import 'dart:math';


class Haversine {
  final Map<String, List<double>> location = {
    "Delhi": [28.6139, 77.2090],
    "Jaipur": [26.9124, 75.7873],
    "Agra": [27.1767, 78.0081],
    "Lucknow": [26.8467, 80.9462],
    "Kanpur": [26.4499, 80.3319],
    "Bhopal": [23.2599, 77.4126],
    "Indore": [22.7196, 75.8577],
    "Nagpur": [21.1458, 79.0882],
    "Raipur": [21.2514, 81.6296],
    "Rajkot": [22.3039, 70.8022],
    "Ahmedabad": [23.0225, 72.5714],
    "Surat": [21.1702, 72.8311],
    "Vadodara": [22.3072, 73.1812],
    "Mumbai": [19.0760, 72.8777],
    "Pune": [18.5204, 73.8567],
    "Nashik": [19.9975, 73.7898],
    "Aurangabad": [19.8762, 75.3433],
    "Hyderabad": [17.3850, 78.4867],
    "Bangalore": [12.9716, 77.5946],
    "Chennai": [13.0827, 80.2707],
  };


  double distance(String a, String b) {
    const r = 6371;
    double toRad(double d) => d * pi / 180;

    final lat1 = location[a]![0];
    final lon1 = location[a]![1];
    final lat2 = location[b]![0];
    final lon2 = location[b]![1];

    final dLat = toRad(lat2 - lat1);
    final dLon = toRad(lon2 - lon1);

    final h = pow(sin(dLat / 2), 2) +
        cos(toRad(lat1)) *
            cos(toRad(lat2)) *
            pow(sin(dLon / 2), 2);

    return r * 2 * atan2(sqrt(h), sqrt(1 - h));
  }
}


class Hop {
  final String to;
  final double fuel;
  final double toll;

  Hop(this.to, this.fuel, this.toll);

  double get cost => fuel + toll;
}


final Map<String, List<Hop>> graph = {
  "Delhi": [
    Hop("Jaipur", 300, 120),
    Hop("Agra", 200, 80),
    Hop("Lucknow", 350, 140),
    Hop("Nagpur", 950, 400),
  ],

  "Jaipur": [
    Hop("Ahmedabad", 420, 160),
    Hop("Indore", 380, 150),
  ],

  "Agra": [
    Hop("Kanpur", 180, 70),
    Hop("Bhopal", 450, 180),
  ],

  "Lucknow": [
    Hop("Kanpur", 120, 40),
  ],

  "Kanpur": [
    Hop("Bhopal", 420, 160),
  ],

  "Bhopal": [
    Hop("Nagpur", 300, 100),
    Hop("Indore", 200, 80),
  ],

  "Indore": [
    Hop("Vadodara", 260, 90),
    Hop("Aurangabad", 300, 120),
  ],

  "Vadodara": [
    Hop("Surat", 180, 60),
  ],

  "Surat": [
    Hop("Mumbai", 280, 120),
  ],

  "Rajkot": [
    Hop("Ahmedabad", 220, 80),
    Hop("Mumbai", 320, 140),
  ],

  "Ahmedabad": [
    Hop("Rajkot", 200, 80),
    Hop("Surat", 230, 90),
  ],

  "Mumbai": [
    Hop("Pune", 180, 70),
    Hop("Nagpur", 350, 150),
    Hop("Nashik", 200, 80),
  ],

  "Pune": [
    Hop("Aurangabad", 240, 90),
  ],

  "Aurangabad": [
    Hop("Nagpur", 260, 100),
  ],

  "Nagpur": [
    Hop("Raipur", 290, 120),
    Hop("Hyderabad", 420, 180),
  ],

  "Raipur": [
    Hop("Hyderabad", 380, 160),
  ],

  "Hyderabad": [
    Hop("Bangalore", 520, 220),
    Hop("Chennai", 620, 260),
  ],

  "Bangalore": [
    Hop("Chennai", 350, 150),
  ],

  "Chennai": [],
};



List<String> aStar(
    String start,
    String goal,
    Haversine h,
    ) {
  final openSet = <String>{start};
  final cameFrom = <String, String>{};

  final gScore = <String, double>{start: 0};
  final fScore = <String, double>{
    start: h.distance(start, goal)
  };

  while (openSet.isNotEmpty) {
    final current = openSet.reduce(
          (a, b) =>
      (fScore[a] ?? 1e18) <
          (fScore[b] ?? 1e18)
          ? a
          : b,
    );

    if (current == goal) {
      return _reconstruct(cameFrom, current);
    }

    openSet.remove(current);

    for (final hop in graph[current]!) {
      final tentativeG =
          gScore[current]! + hop.cost;

      if (tentativeG <
          (gScore[hop.to] ?? 1e18)) {
        cameFrom[hop.to] = current;
        gScore[hop.to] = tentativeG;
        fScore[hop.to] =
            tentativeG +
                h.distance(hop.to, goal);
        openSet.add(hop.to);
      }
    }
  }
  return [];
}

List<String> _reconstruct(
    Map<String, String> cameFrom,
    String current,
    ) {
  final path = [current];
  while (cameFrom.containsKey(current)) {
    current = cameFrom[current]!;
    path.insert(0, current);
  }
  return path;
}


void multiDropRoute(
    String start,
    List<String> drops,
    Haversine h,
    ) {
  var current = start;
  final remaining = List<String>.from(drops);

  print("START AT: $start\n");

  while (remaining.isNotEmpty) {
    /// Pick nearest drop using Haversine
    final next = remaining.reduce(
          (a, b) =>
      h.distance(current, a) <
          h.distance(current, b)
          ? a
          : b,
    );

    print("Next Drop (Haversine): $next");

    /// Find cheapest path using A*
    final route = aStar(current, next, h);
    print("Chosen Route (A*): $route\n");

    current = next;
    remaining.remove(next);
  }

  print("ALL DROPS COMPLETED ✅");
}


void main() {
  final h = Haversine();


  multiDropRoute(
    "Delhi",
    ["Nagpur"],
    h,
  );
}
