import '../../data/models/status_model.dart';

/// Abstract repository interface for Status operations.
abstract class StatusRepository {
  List<StatusModel> getAllStatuses();
  List<StatusModel> getDefaultStatuses();
  StatusModel? getStatusById(String id);
  Future<void> addStatus(StatusModel status);
  Future<void> updateStatus(StatusModel status);
  Future<void> deleteStatus(String id);
  Future<void> reorderStatuses(List<StatusModel> statuses);
}
