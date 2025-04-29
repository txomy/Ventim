import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/search_controller.dart';
import '../widgets/search_result_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  void _onQueryChanged(String value) {
    ref.read(searchControllerProvider.notifier).search(value);
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onQueryChanged,
          decoration: const InputDecoration(
            hintText: 'Suche nach Benutzern, Events, Officials...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: results.isEmpty
          ? const Center(child: Text('Keine Ergebnisse'))
          : ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) =>
                  SearchResultCard(result: results[index]),
            ),
    );
  }
}
