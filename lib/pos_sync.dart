import 'dart:io';


List<Bill> localDB = [];


List<Bill> syncQueue = [];


List<Bill> onlineDB = [];

class Bill {
  final int id;
  final List<String> data;
  String syncStatus;
  int retryCount;

  Bill({
    required this.id,
    required this.data,
    this.syncStatus = "PENDING",
    this.retryCount = 0,
  });

  @override
  String toString() {
    return "Bill(id=$id, status=$syncStatus, retries=$retryCount)";
  }
}


void addBill(List<Bill> bills) {
  localDB.addAll(bills);
  syncQueue.addAll(bills);
}


void syncOnline() {
  print("\nSync started\n");


  final queueSnapshot = List<Bill>.from(syncQueue);

  for (var bill in queueSnapshot) {
    if (bill.syncStatus == "FAILED" || bill.syncStatus == "CONFLICT") {
      continue;
    }

    bill.syncStatus = "SYNCING";
    print("Sync bill ${bill.id}? (Y = success, N = fail, C = conflict): ");

    String? input = stdin.readLineSync();

    if (input == "Y") {
      bill.syncStatus = "SYNCED";
      onlineDB.add(bill);
      syncQueue.remove(bill);
      print("Bill ${bill.id} synced successfully");

    } else if (input == "C") {
      bill.syncStatus = "CONFLICT";
      print("Bill ${bill.id} has a conflict");

    } else {
      bill.retryCount++;

      if (bill.retryCount >= 3) {
        bill.syncStatus = "FAILED";
        print("Bill ${bill.id} marked as FAILED");
      } else {
        bill.syncStatus = "PENDING";
        print("Bill ${bill.id} failed, retry ${bill.retryCount}");
      }
    }
  }
}


void showStatus() {
  print("\nLOCAL DB");
  localDB.forEach(print);

  print("\nSYNC QUEUE");
  syncQueue.forEach(print);

  print("\nONLINE DB");
  onlineDB.forEach(print);
}

void main() {
  Bill b1 = Bill(id: 1, data: ["phone", "charger"]);
  Bill b2 = Bill(id: 2, data: ["tv", "charger"]);
  Bill b3 = Bill(id: 3, data: ["laptop", "charger"]);

  addBill([b1, b2, b3]);

  for (int i = 0; i < 3; i++) {
    syncOnline();
    showStatus();
  }
}
