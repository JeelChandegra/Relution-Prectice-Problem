import 'package:flutter/material.dart';

import 'inventory_services.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final InventoryService service = InventoryService();

  void _addProductDialog() {
    final name = TextEditingController();
    final price = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Product"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: price, decoration: const InputDecoration(labelText: "Price")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await service.addProduct(name.text, int.parse(price.text));
              Navigator.pop(context);
            },
            child: const Text("ADD"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inventory")),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProductDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder(
        stream: service.getProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final data = docs[i];
              return ListTile(
                title: Text(data["name"]),
                subtitle: Text("₹${data["price"]}"),
              );
            },
          );
        },
      ),
    );
  }
}
