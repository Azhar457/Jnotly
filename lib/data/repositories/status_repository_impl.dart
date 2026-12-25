import '../models/status_model.dart';
import '../database/database_service.dart';
import '../../domain/repositories/status_repository.dart';

/// Concrete implementation of StatusRepository using Hive.
class StatusRepositoryImpl implements StatusRepository {
  @override
  List<StatusModel> getAllStatuses() {
    return DatabaseService.statusBox.values.toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  @override
  List<StatusModel> getDefaultStatuses() {
    return DatabaseService.statusBox.values
        .where((s) => s.isDefault)
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  @override
  StatusModel? getStatusById(String id) {
    return DatabaseService.statusBox.get(id);
  }

  @override
  Future<void> addStatus(StatusModel status) async {
    await DatabaseService.statusBox.put(status.id, status);
  }

  @override
  Future<void> updateStatus(StatusModel status) async {
    await DatabaseService.statusBox.put(status.id, status);
  }

  @override
  Future<void> deleteStatus(String id) async {
    await DatabaseService.statusBox.delete(id);
  }

  @override
  Future<void> reorderStatuses(List<StatusModel> statuses) async {
    for (int i = 0; i < statuses.length; i++) {
      final updated = statuses[i].copyWith(priority: i);
      await DatabaseService.statusBox.put(updated.id, updated);
    }
  }
}
