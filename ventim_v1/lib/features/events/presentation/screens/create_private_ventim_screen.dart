import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ventim_v1/features/events/domain/entities/genre.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/data/repositories/event_repository_impl.dart';
import 'package:ventim_v1/features/events/domain/usecases/create_ventim_usecase.dart';
import 'package:go_router/go_router.dart';

class CreatePrivateVentimScreen extends StatefulWidget {
  const CreatePrivateVentimScreen({super.key});

  @override
  State<CreatePrivateVentimScreen> createState() => _CreatePrivateVentimScreenState();
}

class _CreatePrivateVentimScreenState extends State<CreatePrivateVentimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _selectedDateTime;
  Genre? _selectedGenre;
  double _popularity = 50;
  bool _request = false;

  // 👉 HIER
  List<String> _whitelist = [];

  // Zum Testen
  final List<Map<String, String>> _mockFriends = [
    {'id': 'user123', 'name': 'Alex'},
    {'id': 'user456', 'name': 'Maya'},
    {'id': 'user789', 'name': 'Tom'},
  ];

  void _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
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
      _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _showWhitelistDialog() async {
    final selected = Set<String>.from(_whitelist); // Kopie vom aktuellen Stand

    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Whitelist auswählen"),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: _mockFriends.map((friend) {
                    final isSelected = selected.contains(friend['id']);
                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(friend['name']!),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selected.add(friend['id']!);
                          } else {
                            selected.remove(friend['id']);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Abbrechen"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, selected.toList()),
                  child: const Text("Fertig"),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _whitelist = result;
      });
    }
  }



  void _submit() async {
    if (!_formKey.currentState!.validate() || _selectedDateTime == null || _selectedGenre == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte alle Felder ausfüllen")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nicht eingeloggt")),
      );
      return;
    }

    final docId = FirebaseFirestore.instance.collection('ventim_events').doc().id;

    final event = VentimEventEntity(
      id: docId,
      name: _titleController.text,
      location: _locationController.text,
      dateTime: _selectedDateTime!,
      description: _descriptionController.text,
      genre: _selectedGenre!,
      popularity: _popularity,
      isPrivate: true,
      request: _request,
      mutual: false, 
      organizerIds: [user.uid],
      promoterIds: [],
      guestIds: [],
      whitelistIds: _whitelist,
      requestlistIds: [],
      type: VentimType.private,
    );

    final useCase = CreateVentimUseCase(EventRepositoryImpl(FirebaseFirestore.instance));

    try {
      await useCase(event);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Private Ventim erstellt ✅")));
      context.go('/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Fehler: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Private Ventim erstellen")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titel"),
                validator: (value) => value == null || value.isEmpty ? 'Titel eingeben' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Beschreibung"),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: "Location"),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_selectedDateTime != null
                    ? "Datum: ${_selectedDateTime.toString()}"
                    : "Datum auswählen"),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDateTime,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.group_add),
                label: const Text("Whitelist auswählen"),
                onPressed: _showWhitelistDialog,
              ),
              const SizedBox(height: 8),
              Text("Ausgewählt: ${_whitelist.length} Nutzer", style: Theme.of(context).textTheme.bodyMedium),
              DropdownButtonFormField<Genre>(
                value: _selectedGenre,
                items: Genre.values
                    .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g.label),
                        ))
                    .toList(),
                onChanged: (g) => setState(() => _selectedGenre = g),
                decoration: const InputDecoration(labelText: "Genre"),
              ),
              const SizedBox(height: 12),
              Text("Popularity: ${_popularity.round()}"),
              Slider(
                value: _popularity,
                min: 0,
                max: 100,
                divisions: 100,
                label: _popularity.round().toString(),
                onChanged: (v) => setState(() => _popularity = v),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Beitritt nur mit Anfrage (Request)"),
                value: _request,
                onChanged: (v) => setState(() => _request = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text("Ventim erstellen"),
                onPressed: _submit,
              )
            ],
          ),
        ),
      ),
    );
  }
}
