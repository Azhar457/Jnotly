import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/status_provider.dart';

/// Status Rules screen — theme aware.
class StatusRulesScreen extends StatelessWidget {
  const StatusRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Consumer<StatusProvider>(
      builder: (context, statusProvider, _) {
        final statuses = statusProvider.statuses;
        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            backgroundColor: cs.surfaceContainerLowest,
            leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
            title: Text('Aturan Status', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
            actions: [
              IconButton(
                icon: Icon(Icons.add, color: cs.primary),
                onPressed: () => Navigator.pushNamed(context, '/add-edit-status'),
              ),
            ],
          ),
          body: statuses.isEmpty
              ? Center(child: Text('Tidak ada aturan status', style: TextStyle(color: cs.onSurfaceVariant)))
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: statuses.length,
                  // onReorder: statusProvider.reorderStatuses,
                  itemBuilder: (ctx, i) {
                    final status = statuses[i];
                    return Container(
                      key: ValueKey(status.id),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          Icon(Icons.drag_handle, color: cs.outlineVariant, size: 20),
                          const SizedBox(width: 12),
                          Container(width: 16, height: 16, decoration: BoxDecoration(color: Color(status.colorValue), shape: BoxShape.circle)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(status.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                                Text(
                                  status.triggerDays >= 0 ? 'H-${status.triggerDays} hari' : 'Manual',
                                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          if (!status.isDefault)
                            IconButton(
                              icon: Icon(Icons.edit_outlined, size: 18, color: cs.onSurfaceVariant),
                              onPressed: () => Navigator.pushNamed(context, '/add-edit-status', arguments: status.id),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
