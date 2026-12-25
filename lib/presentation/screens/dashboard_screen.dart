import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:io' as io;
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../providers/note_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/summary_card_widget.dart';
import '../widgets/note_card_widget.dart';

/// Dashboard screen matching the Stitch design (03_dashboard).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Consumer<NoteProvider>(
      builder: (context, noteProvider, _) {
        return Scaffold(
          backgroundColor: cs.surface,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: cs.surfaceContainerLowest,
                elevation: 0,
                title: Text(
                  'JNOTLY',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: cs.primary,
                    letterSpacing: -0.5,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(Icons.search, color: cs.onSurfaceVariant),
                    onPressed: () => _showSearch(context, noteProvider),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed('/profile'),
                      child: Consumer<SettingsProvider>(
                        builder: (context, settings, _) {
                          final photo = settings.profilePhotoPath;
                          final hasPhoto = !kIsWeb && photo.isNotEmpty && io.File(photo).existsSync();
                          return CircleAvatar(
                            radius: 18,
                            backgroundColor: cs.surfaceContainerHigh,
                            backgroundImage: hasPhoto ? ResizeImage(FileImage(io.File(photo)), width: 96, height: 96) : null,
                            child: hasPhoto
                                ? null
                                : Icon(
                                    Icons.person,
                                    size: 20,
                                    color: cs.onSurfaceVariant,
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 8),
                    Text(
                      'Ringkasan Acara',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola rencana Anda hari ini.',
                      style: TextStyle(
                        fontSize: 14,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SummaryCardWidget(
                      label: 'Total Acara',
                      count: noteProvider.totalNotes,
                      icon: Icons.description_outlined,
                      accentColor: cs.primary,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCardWidget(
                            label: 'On Track',
                            count: noteProvider.onTrackCount,
                            icon: Icons.check_circle_outline,
                            accentColor: AppColors.statusCompleted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SummaryCardWidget(
                            label: 'Urgent',
                            count: noteProvider.urgentCount,
                            icon: Icons.priority_high_rounded,
                            accentColor: AppColors.statusUrgent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _FilterChips(
                      activeFilter: noteProvider.activeFilter,
                      onFilterChanged: noteProvider.setFilter,
                    ),
                    const SizedBox(height: 20),
                    if (noteProvider.notes.isEmpty)
                      _EmptyState()
                    else
                      ...noteProvider.notes.map(
                        (note) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: NoteCardWidget(
                            note: note,
                            status: noteProvider.getStatusForNote(note),
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed('/note-detail', arguments: note.id),
                          ),
                        ),
                      ),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
          floatingActionButton: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: AppColors.ctaGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: cs.primary.withAlpha(90),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).pushNamed('/create-note'),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSearch(BuildContext context, NoteProvider provider) {
    showSearch(context: context, delegate: _NoteSearchDelegate(provider));
  }
}

class _FilterChips extends StatelessWidget {
  final String activeFilter;
  final ValueChanged<String> onFilterChanged;
  const _FilterChips({
    required this.activeFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filters = ['all', 'On Track', 'Urgent', 'Completed'];
    final labels = ['Semua', 'On Track', 'Urgent', 'Selesai'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(filters.length, (i) {
          final isActive = activeFilter == filters[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onFilterChanged(filters[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isActive ? cs.primary : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: isActive ? cs.onPrimary : cs.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.event_note_outlined,
                size: 48,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Acara',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + untuk membuat acara pertama Anda',
              style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteSearchDelegate extends SearchDelegate<String> {
  final NoteProvider provider;
  _NoteSearchDelegate(this.provider);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, ''),
  );

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    provider.setSearchQuery(query);
    final results = provider.notes;
    if (results.isEmpty) return const Center(child: Text('Tidak ada hasil'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final note = results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NoteCardWidget(
            note: note,
            status: provider.getStatusForNote(note),
            onTap: () {
              close(context, '');
              Navigator.of(
                context,
              ).pushNamed('/note-detail', arguments: note.id);
            },
          ),
        );
      },
    );
  }
}
