import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/note_provider.dart';
import '../providers/ad_provider.dart'; // import AdProvider
import '../../core/utils/status_calculator.dart';
import '../providers/status_provider.dart';

/// Create Note screen with multi-day event support.
class CreateNoteScreen extends StatefulWidget {
  const CreateNoteScreen({super.key});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _selectedDate;
  DateTime? _selectedEndDate;
  bool _isMultiDay = false;
  bool _hasReminder = false;
  TimeOfDay? _reminderTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({bool isEndDate = false}) async {
    final initialDate = isEndDate
        ? (_selectedEndDate ?? _selectedDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 31)))
        : (_selectedDate ?? DateTime.now().add(const Duration(days: 30)));
    final firstDate = isEndDate ? (_selectedDate ?? DateTime.now()) : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        if (isEndDate) {
          _selectedEndDate = picked;
        } else {
          _selectedDate = picked;
          // Reset end date if it's before new start date
          if (_selectedEndDate != null && _selectedEndDate!.isBefore(picked)) {
            _selectedEndDate = null;
          }
        }
      });
    }
  }

  void _saveNote() {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih tanggal acara terlebih dahulu')),
        );
      }
      return;
    }

    context.read<NoteProvider>().createNote(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      eventDate: _selectedDate!,
      eventEndDate: _isMultiDay ? _selectedEndDate : null,
      hasReminder: _hasReminder,
      reminderTime: _reminderTime,
    );

    if (context.mounted) {
      context.read<AdProvider>().onEventCreated();
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateFormat = DateFormat('dd MMMM yyyy', 'id');

    // Predict status
    String predictedStatus = '';
    Color predictedColor = cs.primary;
    if (_selectedDate != null) {
      final statuses = context.read<StatusProvider>().statuses.where((s) => s.name != 'Completed').toList();
      if (statuses.isNotEmpty) {
        final status = StatusCalculator.calculateStatus(eventDate: _selectedDate!, currentDate: DateTime.now(), statusRules: statuses);
        predictedStatus = status.name;
        predictedColor = Color(status.colorValue);
      }
    }

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.of(context).pop()),
        title: Text('Acara Baru', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(onPressed: _saveNote, child: Text('Simpan', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 15))),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text('Judul Acara', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'Contoh: Wedding Raisa & Hamish'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Judul harus diisi' : null,
              ),
              const SizedBox(height: 24),

              // Description
              Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
              const SizedBox(height: 8),
              TextFormField(controller: _descController, maxLines: 4, decoration: const InputDecoration(hintText: 'Tambahkan detail acara... (opsional)')),
              const SizedBox(height: 24),

              // Multi-day toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Icon(Icons.date_range, color: cs.primary, size: 22),
                      const SizedBox(width: 12),
                      Text('Acara Multi-Hari', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: cs.onSurface)),
                    ]),
                    Switch(value: _isMultiDay, onChanged: (v) => setState(() { _isMultiDay = v; if (!v) _selectedEndDate = null; })),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Start date
              Text(_isMultiDay ? 'Tanggal Mulai' : 'Tanggal Acara', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 20, color: cs.primary),
                      const SizedBox(width: 12),
                      Text(
                        _selectedDate != null ? dateFormat.format(_selectedDate!) : 'Pilih tanggal',
                        style: TextStyle(fontSize: 15, color: _selectedDate != null ? cs.onSurface : cs.onSurfaceVariant.withAlpha(150)),
                      ),
                    ],
                  ),
                ),
              ),

              // End date (multi-day only)
              if (_isMultiDay) ...[
                const SizedBox(height: 16),
                Text('Tanggal Selesai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    if (_selectedDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih tanggal mulai dulu')));
                      return;
                    }
                    _pickDate(isEndDate: true);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 20, color: cs.primary),
                        const SizedBox(width: 12),
                        Text(
                          _selectedEndDate != null ? dateFormat.format(_selectedEndDate!) : 'Pilih tanggal selesai',
                          style: TextStyle(fontSize: 15, color: _selectedEndDate != null ? cs.onSurface : cs.onSurfaceVariant.withAlpha(150)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Status preview
              if (_selectedDate != null && predictedStatus.isNotEmpty) ...[
                Text('Prediksi Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: predictedColor.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Container(width: 12, height: 12, decoration: BoxDecoration(color: predictedColor, shape: BoxShape.circle)),
                      const SizedBox(width: 12),
                      Text(predictedStatus, style: TextStyle(color: predictedColor, fontWeight: FontWeight.w700, fontSize: 15)),
                      const Spacer(),
                      Text(StatusCalculator.getCountdownText(_selectedDate!), style: TextStyle(color: predictedColor, fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Reminder toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Icon(Icons.notifications_outlined, color: cs.primary, size: 22),
                          const SizedBox(width: 12),
                          Text('Set Pengingat', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: cs.onSurface)),
                        ]),
                        Switch(value: _hasReminder, onChanged: (v) {
                          setState(() {
                            _hasReminder = v;
                            if (v && _reminderTime == null) {
                              _reminderTime = const TimeOfDay(hour: 9, minute: 0);
                            }
                          });
                        }),
                      ],
                    ),
                    if (_hasReminder) ...[
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Waktu Pengingat', style: TextStyle(color: cs.onSurfaceVariant)),
                          TextButton(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
                              );
                              if (picked != null) {
                                setState(() => _reminderTime = picked);
                              }
                            },
                            child: Text(
                              _reminderTime?.format(context) ?? '09:00',
                              style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
