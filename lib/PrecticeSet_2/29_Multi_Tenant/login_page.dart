import 'package:flutter/material.dart';
import 'package:reluition/PrecticeSet_2/29_Multi_Tenant/tenent_service.dart';
import 'auth_service.dart';

import 'inventory_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final auth = AuthService();
  final tenantService = TenantService();
  final company = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: password, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
            TextField(controller: company, decoration: const InputDecoration(labelText: "Password"), obscureText: true),

            ElevatedButton(
              child: const Text("Sign Up"),
              onPressed: () async {
                await auth.signUp(email.text, password.text);
                await tenantService.createTenant(company.text);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const InventoryPage()),
                );
              },
            ),

            ElevatedButton(
              child: const Text("Login"),
              onPressed: () async {
                await auth.login(email.text, password.text);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const InventoryPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
