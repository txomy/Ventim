import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  DateTime? _selectedDateTime;
  bool _isPrivate = false;

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_selectedDateTime == null || _title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Titel und Datum sind erforderlich')),
      );
      return;
    }

    final eventData = {
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'location': _location.text.trim(),
      'dateTime': Timestamp.fromDate(_selectedDateTime!),
      'isPrivate': _isPrivate,
      'organizerId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'whitelist': [],
    };

    await FirebaseFirestore.instance.collection('ventim_events').add(eventData);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event erfolgreich erstellt')),
    );

    Navigator.pop(context);
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ventim erstellen")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _title, decoration: const InputDecoration(labelText: "Titel")),
              TextField(controller: _description, decoration: const InputDecoration(labelText: "Beschreibung")),
              TextField(controller: _location, decoration: const InputDecoration(labelText: "Ort")),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(_selectedDateTime == null
                        ? 'Kein Datum gewählt'
                        : 'Start: ${_selectedDateTime.toString()}'),
                  ),
                  ElevatedButton(
                    onPressed: _pickDateTime,
                    child: const Text("Datum wählen"),
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text("Event privat?"),
                value: _isPrivate,
                onChanged: (val) => setState(() => _isPrivate = val),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: const Text("Event erstellen"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
