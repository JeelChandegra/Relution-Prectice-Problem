class Item {
  final String name;
  final double weight;
  final double volume;

  Item(this.name, this.weight, this.volume);
}

class Bin {
  final int id;
  final double maxWeight;
  final double maxVolume;

  double currentWeight = 0;
  double currentVolume = 0;
  final List<Item> items = [];

  Bin(this.id, this.maxWeight, this.maxVolume);

  bool canFit(Item item) {
    return currentWeight + item.weight <= maxWeight &&
        currentVolume + item.volume <= maxVolume;
  }

  void addItem(Item item) {
    currentWeight += item.weight;
    currentVolume += item.volume;
    items.add(item);
  }

  double get weightUtilization =>
      (currentWeight / maxWeight) * 100;

  double get volumeUtilization =>
      (currentVolume / maxVolume) * 100;
}

class Warehouse {
  final double binMaxWeight;
  final double binMaxVolume;
  final List<Bin> bins = [];

  Warehouse(this.binMaxWeight, this.binMaxVolume);

  void allocateItem(Item item) {
    // FIFO: check bins in order
    for (final bin in bins) {
      if (bin.canFit(item)) {
        bin.addItem(item);
        return;
      }
    }

    // No bin could fit → create new bin
    final newBin = Bin(bins.length + 1, binMaxWeight, binMaxVolume);
    newBin.addItem(item);
    bins.add(newBin);
  }

  void printStatus() {
    for (final bin in bins) {
      print(
        'Bin ${bin.id}: '
            'Weight ${bin.currentWeight}/${bin.maxWeight} '
            '(${bin.weightUtilization.toStringAsFixed(1)}%), '
            'Volume ${bin.currentVolume}/${bin.maxVolume} '
            '(${bin.volumeUtilization.toStringAsFixed(1)}%)',
      );
    }
  }
}

void main() {
  final warehouse = Warehouse(100, 100);

  final items = [
    Item("Waste A", 30, 40),
    Item("Waste B", 20, 30),
    Item("Waste C", 50, 20),
    Item("Waste D", 40, 50),
  ];

  for (final item in items) {
    warehouse.allocateItem(item);
  }

  warehouse.printStatus();
}
