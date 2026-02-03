import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TenantService {
  final _db = FirebaseFirestore.instance;

  Future<String> createTenant(String companyName) async {
      final uid = FirebaseAuth.instance.currentUser!.uid;

    // create tenant
    final tenantRef = await _db.collection("tenants").add({
      "name": companyName,
      "owner": uid,
      "createdAt": FieldValue.serverTimestamp(),
    });

    // link user -> tenant
    await _db.collection("users").doc(uid).set({
      "email": FirebaseAuth.instance.currentUser!.email,
      "tenantId": tenantRef.id,
    });

    return tenantRef.id;
  }

  Future<String> getTenantId() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snap = await _db.collection("users").doc(uid).get();

    if (!snap.exists || snap.data()?["tenantId"] == null) {
      throw Exception("tenantId is NULL. Tenant not created.");
    }

    return snap["tenantId"];
  }
}
