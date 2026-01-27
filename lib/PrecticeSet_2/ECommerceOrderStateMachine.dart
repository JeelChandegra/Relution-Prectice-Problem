enum OrderState {
  created,
  paid,
  packed,
  shipped,
  delivered,
  returned,
}

class TimelineEntry {
  final DateTime time;
  final OrderState state;

  TimelineEntry(this.time, this.state);

  @override
  String toString() {
    return '${time.toIso8601String()} → ${state.name.toUpperCase()}';
  }
}

class OrderEngine {
  OrderState? currentState;
  final List<TimelineEntry> timeline = [];


  bool _transition(OrderState from, OrderState to) {
    if (currentState != from) {
      return false;
    }
    currentState = to;
    timeline.add(TimelineEntry(DateTime.now(), to));
    return true;
  }



  bool create() {
    if (currentState != null) {
      return false;
    }
    currentState = OrderState.created;
    timeline.add(TimelineEntry(DateTime.now(), OrderState.created));
    return true;
  }

  bool pay() {
    return _transition(OrderState.created, OrderState.paid);
  }

  bool pack() {
    return _transition(OrderState.paid, OrderState.packed);
  }

  bool ship() {
    return _transition(OrderState.packed, OrderState.shipped);
  }

  bool deliver() {
    return _transition(OrderState.shipped, OrderState.delivered);
  }

  bool returnOrder() {
    return _transition(OrderState.delivered, OrderState.returned);
  }


  void printTimeline() {
    print('\n--- ORDER TIMELINE ---');
    for (var entry in timeline) {
      print(entry);
    }
    print('---------------------');
  }
}

void main() {
  OrderEngine order = OrderEngine();

  print(order.create());
  print(order.pay());
  print(order.ship());
  print(order.pack());
  print(order.ship());
  print(order.deliver());
  print(order.returnOrder());

  order.printTimeline();
}
