import 'package:flutter/material.dart';

class CreatePrivateVentimScreen extends StatelessWidget {
  const CreatePrivateVentimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Private Ventim erstellen")),
      body: const Center(
        child: Text("Private Ventim Formular hier (inkl. Whitelist)"),
      ),
    );
  }
}
