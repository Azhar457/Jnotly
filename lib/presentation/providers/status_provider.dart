import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/status_model.dart';
import '../../data/repositories/status_repository_impl.dart';

/// Provider for managing status rules state.
class StatusProvider extends ChangeNotifier {
  final StatusRepositoryImpl _statusRepo = StatusRepositoryImpl();
  final Uuid _uuid = const Uuid();

  List<StatusModel> _statuses = [];

  List<StatusModel> get statuses => _statuses;
  List<StatusModel> get defaultStatuses =>
      _statuses.where((s) => s.isDefault).toList();
  List<StatusModel> get customStatuses =>
      _statuses.where((s) => !s.isDefault).toList();

  /// Load all statuses from database.
  void loadStatuses() {
    _statuses = _statusRepo.getAllStatuses();
    notifyListeners();
  }

  /// Get status by ID.
  StatusModel? getStatusById(String id) => _statusRepo.getStatusById(id);

  /// Add a new custom status.
  Future<void> addStatus({
    required String name,
    required String color,
    required int triggerDays,
  }) async {
    final status = StatusModel(
      id: _uuid.v4(),
      name: name,
      color: color,
      triggerDays: triggerDays,
      isDefault: false,
      priority: _statuses.length,
    );
    await _statusRepo.addStatus(status);
    loadStatuses();
  }

  /// Update an existing status.
  Future<void> updateStatus(StatusModel status) async {
    await _statusRepo.updateStatus(status);
    loadStatuses();
  }

  /// Delete a custom status (default statuses cannot be deleted).
  Future<void> deleteStatus(String id) async {
    final status = _statusRepo.getStatusById(id);
    if (status != null && !status.isDefault) {
      await _statusRepo.deleteStatus(id);
      loadStatuses();
    }
  }

  /// Reorder statuses.
  Future<void> reorderStatuses(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final item = _statuses.removeAt(oldIndex);
    _statuses.insert(newIndex, item);
    await _statusRepo.reorderStatuses(_statuses);
    notifyListeners();
  }
}
