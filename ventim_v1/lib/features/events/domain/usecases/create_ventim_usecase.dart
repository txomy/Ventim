import 'package:ventim_v1/features/events/domain/entities/ventim_event_entity.dart';
import 'package:ventim_v1/features/events/domain/repositories/event_repository.dart';

class CreateVentimUseCase {
  final EventRepository repository;

  CreateVentimUseCase(this.repository);

  Future<void> call(VentimEventEntity event) async {
    await repository.createVentimEvent(event);
  }
}
