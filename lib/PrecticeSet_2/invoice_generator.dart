// GST Invoice Generator (Dart CLI)

class Gst {
  final double? igst;
  final double? cgst;
  final double? sgst;

  Gst.igst({required double igst})
      : igst = igst,
        cgst = null,
        sgst = null;

  Gst.cgstSgst({required double cgst, required double sgst})
      : igst = null,
        cgst = cgst,
        sgst = sgst;
}

class Item {
  final String name;
  final String hsn;
  final int quantity;
  final double price;
  final double gstRate;

  Item({
    required this.name,
    required this.hsn,
    required this.quantity,
    required this.price,
    required this.gstRate,
  });

  double get total => quantity * price;
}

class Party {
  final String name;
  final String state;

  Party({required this.name, required this.state});
}

Map<String, double> groupByHsn(List<Item> items) {
  final Map<String, double> result = {};

  for (final item in items) {
    result[item.hsn] = (result[item.hsn] ?? 0) + item.total;
  }

  return result;
}

Gst calculateGst({
  required double taxableAmount,
  required double gstRate,
  required bool isInterState,
}) {
  final gstAmount = taxableAmount * gstRate / 100;

  if (isInterState) {
    return Gst.igst(igst: gstAmount);
  } else {
    return Gst.cgstSgst(
      cgst: gstAmount / 2,
      sgst: gstAmount / 2,
    );
  }
}

class Invoice {
  final Party seller;
  final Party buyer;
  final List<Item> items;
  final bool reverseCharge;

  Invoice({
    required this.seller,
    required this.buyer,
    required this.items,
    this.reverseCharge = false,
  });

  bool get isInterState => seller.state != buyer.state;

  double get subTotal =>
      items.fold(0, (sum, item) => sum + item.total);

  void printInvoice() {
    print("\n=========== GST INVOICE ===========\n");

    print("Seller : ${seller.name} (${seller.state})");
    print("Buyer  : ${buyer.name} (${buyer.state})");

    if (reverseCharge) {
      print("Reverse Charge: YES");
    }

    print("\nItems:");
    print("----------------------------------");
    for (final item in items) {
      print(
          "${item.name} | HSN ${item.hsn} | Qty ${item.quantity} | ₹${item.total}");
    }

    print("\nHSN SUMMARY:");
    print("----------------------------------");

    final hsnGroups = groupByHsn(items);

    double totalIgst = 0;
    double totalCgst = 0;
    double totalSgst = 0;

    hsnGroups.forEach((hsn, taxable) {
      final gstRate =
          items.firstWhere((item) => item.hsn == hsn).gstRate;

      final gst = calculateGst(
        taxableAmount: taxable,
        gstRate: gstRate,
        isInterState: isInterState,
      );

      print("HSN $hsn | Taxable ₹$taxable | GST $gstRate%");

      if (gst.igst != null) {
        print("  IGST : ₹${gst.igst}");
        totalIgst += gst.igst!;
      } else {
        print("  CGST : ₹${gst.cgst}");
        print("  SGST : ₹${gst.sgst}");
        totalCgst += gst.cgst!;
        totalSgst += gst.sgst!;
      }
    });

    final totalTax = totalIgst + totalCgst + totalSgst;

    print("\nTOTALS:");
    print("----------------------------------");
    print("Sub Total : ₹$subTotal");

    if (isInterState) {
      print("IGST      : ₹$totalIgst");
    } else {
      print("CGST      : ₹$totalCgst");
      print("SGST      : ₹$totalSgst");
    }

    print("Total GST : ₹$totalTax");

    if (reverseCharge) {
      print("\nNOTE: Tax payable under Reverse Charge.");
      print("Amount Payable by Buyer: ₹$subTotal");
    } else {
      print("------------------------------");
      print("Grand Total: ₹${subTotal + totalTax}");
    }

    print("\n==================================\n");
  }
}

void main() {
  final seller = Party(name: "ABC Traders", state: "MH");
  final buyer = Party(name: "XYZ Stores", state: "MH");

  final items = [
    Item(
      name: "Laptop",
      hsn: "8471",
      quantity: 1,
      price: 50000,
      gstRate: 18,
    ),
    Item(
      name: "Mouse",
      hsn: "8471",
      quantity: 2,
      price: 500,
      gstRate: 18,
    ),
    Item(
      name: "Rice",
      hsn: "1006",
      quantity: 5,
      price: 1000,
      gstRate: 5,
    ),
  ];

  final invoice = Invoice(
    seller: seller,
    buyer: buyer,
    items: items,
    reverseCharge: true,
  );

  invoice.printInvoice();
}
