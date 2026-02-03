import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reluition/PrecticeSet_2/29_Multi_Tenant/tenent_service.dart';


class InventoryService {
  final _db = FirebaseFirestore.instance;
  final TenantService tenantService = TenantService();

  Future<void> addProduct(String name, int price) async {
    final tenantId = await tenantService.getTenantId();

    await _db.collection("inventory").add({
      "name": name,
      "price": price,
      "tenantId": tenantId,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getProducts() async* {
    final tenantId = await tenantService.getTenantId();

    yield* _db
        .collection("inventory")
        .where("tenantId", isEqualTo: tenantId)
        .snapshots();
  }
}
