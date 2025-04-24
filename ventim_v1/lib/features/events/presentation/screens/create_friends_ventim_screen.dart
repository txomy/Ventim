import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:ventim_v1/features/events/domain/entities/genre.dart';
import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/data/repositories/event_repository_impl.dart';
import 'package:ventim_v1/features/events/domain/usecases/create_ventim_usecase.dart';

class CreateFriendsVentimScreen extends StatefulWidget {
  const CreateFriendsVentimScreen({super.key});

  @override
  State<CreateFriendsVentimScreen> createState() => _CreateFriendsVentimScreenState();
}

class _CreateFriendsVentimScreenState extends State<CreateFriendsVentimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _selectedDateTime;
  Genre? _selectedGenre;
  double _popularity = 50;
  bool _mutual = false;
  bool _request = false;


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
      mutual: _mutual,
      organizerIds: [user.uid],
      promoterIds: [],
      guestIds: [],
      whitelistIds: [],
      requestlistIds: [],
      type: VentimType.friends,
    );

    final useCase = CreateVentimUseCase(EventRepositoryImpl(FirebaseFirestore.instance));

    try {
      await useCase(event);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Friends Ventim erstellt ✅")));
      context.go('/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Fehler: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Friends Ventim erstellen")),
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
                title: const Text("Mutuals dürfen das Event sehen"),
                value: _mutual,
                onChanged: (v) => setState(() => _mutual = v),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text("Beitritt nur mit Anfrage (Request)"),
                value: _request,
                onChanged: (v) => setState(() => _request = v),
              ),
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
