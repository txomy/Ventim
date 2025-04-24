import 'package:flutter/material.dart';

class CreateFriendsVentimScreen extends StatelessWidget {
  const CreateFriendsVentimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Friends Ventim erstellen")),
      body: const Center(
        child: Text("Friends Ventim Formular hier (inkl. mutual-Switch)"),
      ),
    );
  }
}
