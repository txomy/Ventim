import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/search_result_entity.dart';

class SearchResultCard extends StatelessWidget {
  final SearchResultEntity result;

  const SearchResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (result.type) {
      case SearchResultType.user:
        icon = Icons.person;
        break;
      case SearchResultType.ventim:
        icon = Icons.event;
        break;
      case SearchResultType.official:
        icon = Icons.verified;
        break;
    }

    return ListTile(
      leading: Icon(icon),
      title: Text(result.title),
      subtitle: Text(result.subtitle),
      onTap: () {
        switch (result.type) {
          case SearchResultType.user:
            context.go('/userProfile/${result.id}'); // oder eine UserProfileRoute
            break;
          case SearchResultType.ventim:
            context.go('/ventim/${result.id}'); // Detailansicht Ventim Event
            break;
          case SearchResultType.official:
            context.go('/official/${result.id}'); // Detailansicht Official Event
            break;
        }
      },
    );
  }
}
