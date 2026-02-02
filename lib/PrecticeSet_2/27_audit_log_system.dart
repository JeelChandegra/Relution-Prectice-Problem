class AuditLog {
  final String actor;
  final String action;       // what happened
  final DateTime timestamp;  // when it happened
  final Map<String, dynamic> changes; // what changed

  AuditLog({
    required this.actor,
    required this.action,
    required this.timestamp,
    required this.changes,
  });

  @override
  String toString() {
    return '''
Actor: $actor 
Action: $action
Time: $timestamp
Changes: $changes
-----------------------
''';
  }
}

class AuditLogSystem {
  final List<AuditLog> _logs = [];

  void logAction({
    required String actor,
    required String action,
    required Map<String, dynamic> changes,
  }) {
    final log = AuditLog(
      actor: actor,
      action: action,
      timestamp: DateTime.now(),
      changes: changes,
    );

    _logs.add(log); // append only (immutable concept)
  }

  void showLogs() {
    for (var log in _logs) {
      print(log);
    }
  }
}

void main() {
  final audit = AuditLogSystem();

  audit.logAction(
    actor: "admin_1",
    action: "UPDATE_PRICE",
    changes: {
      "price": "100 → 120",
    },
  );

  audit.logAction(
    actor: "admin_2",
    action: "DELETE_USER",
    changes: {
      "userId": "user_45",
    },
  );

  audit.showLogs();
}
