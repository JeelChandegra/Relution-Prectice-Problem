enum SyncStatus { pending, synced, failed }

class Bill {
  final String id;
  final double amount;
  SyncStatus status;
  int retryCount;

  Bill(this.id, this.amount)
      : status = SyncStatus.pending,
        retryCount = 0;

  @override
  String toString() {
    return 'Bill{id: $id, amount: $amount, status: $status, retry: $retryCount}';
  }
}

class OfflinePOS {
  bool isOnline;
  List<Bill> localBills = [];

  OfflinePOS({this.isOnline = false});

  // Create a sale
  void createSale(String id, double amount) {
    Bill bill = Bill(id, amount);
    localBills.add(bill);
    print('Saved locally: $bill');

    if (isOnline) {
      syncBill(bill);
    }
  }

  // Try to sync one bill
  void syncBill(Bill bill) {
    print('Trying to sync bill ${bill.id}');

    bool serverSuccess = simulateServerResponse();

    if (serverSuccess) {
      bill.status = SyncStatus.synced;
      print('Bill ${bill.id} synced successfully');
    } else {
      bill.status = SyncStatus.failed;
      bill.retryCount++;
      print('Bill ${bill.id} failed to sync');
    }
  }

  // Sync all pending / failed bills
  void syncAll() {
    if (!isOnline) {
      print('Cannot sync, offline');
      return;
    }

    for (var bill in localBills) {
      if (bill.status != SyncStatus.synced) {
        syncBill(bill);
      }
    }
  }

  // Fake server response
  bool simulateServerResponse() {
    return DateTime.now().second % 2 == 0; // random-ish
  }
}

void main() {
  OfflinePOS pos = OfflinePOS(isOnline: false);

  // Offline sales
  pos.createSale('B001', 250.0);
  pos.createSale('B002', 400.0);

  // Go online
  print('\n--- Internet is back ---\n');
  pos.isOnline = true;

  // Try syncing
  pos.syncAll();

  // Final state
  print('\n--- Final Bills ---');
  for (var bill in pos.localBills) {
    print(bill);
  }
}
