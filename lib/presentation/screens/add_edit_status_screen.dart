import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../providers/status_provider.dart';

/// Add/Edit Status screen — theme aware.
class AddEditStatusScreen extends StatefulWidget {
  const AddEditStatusScreen({super.key});

  @override
  State<AddEditStatusScreen> createState() => _AddEditStatusScreenState();
}

class _AddEditStatusScreenState extends State<AddEditStatusScreen> {
  final _nameCtrl = TextEditingController();
  Color _selectedColor = const Color(0xFF3B82F6);
  int _triggerDays = 30;
  bool _isEditing = false;
  String? _editId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final statusId = ModalRoute.of(context)?.settings.arguments as String?;
    if (statusId != null && !_isEditing) {
      final status = context.read<StatusProvider>().getStatusById(statusId);
      if (status != null) {
        _nameCtrl.text = status.name;
        _selectedColor = Color(status.colorValue);
        _triggerDays = status.triggerDays;
        _isEditing = true;
        _editId = statusId;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _pickColor() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Warna'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _selectedColor,
            onColorChanged: (c) => setState(() => _selectedColor = c),
            enableAlpha: false,
            hexInputBar: true,
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Selesai'))],
      ),
    );
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama status harus diisi')));
      return;
    }
    final hexColor = '#${_selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    final provider = context.read<StatusProvider>();

    if (_isEditing && _editId != null) {
      final existing = provider.getStatusById(_editId!);
      if (existing != null) {
        provider.updateStatus(existing.copyWith(name: _nameCtrl.text.trim(), color: hexColor, triggerDays: _triggerDays));
      }
    } else {
      provider.addStatus(name: _nameCtrl.text.trim(), color: hexColor, triggerDays: _triggerDays);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text(_isEditing ? 'Edit Status' : 'Status Baru', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
        actions: [
          TextButton(onPressed: _save, child: Text('Simpan', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
            const SizedBox(height: 8),
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Contoh: In Progress')),
            const SizedBox(height: 24),

            Text('Warna', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickColor,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Container(width: 32, height: 32, decoration: BoxDecoration(color: _selectedColor, borderRadius: BorderRadius.circular(8))),
                    const SizedBox(width: 12),
                    Text('#${_selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}', style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Icon(Icons.palette, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text('Trigger (H-X hari)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  Text('H-$_triggerDays', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Slider(
                      value: _triggerDays.toDouble(),
                      min: 0, max: 120,
                      divisions: 24,
                      label: 'H-$_triggerDays',
                      onChanged: (v) => setState(() => _triggerDays = v.round()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Preview
            Text('Preview', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: _selectedColor.withAlpha(20), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: _selectedColor, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Text(_nameCtrl.text.isEmpty ? 'Nama Status' : _nameCtrl.text, style: TextStyle(color: _selectedColor, fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
            ),

            // Delete button (edit mode only)
            if (_isEditing && _editId != null) ...[
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<StatusProvider>().deleteStatus(_editId!);
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.delete_outline, color: cs.error),
                  label: Text('Hapus Status', style: TextStyle(color: cs.error)),
                  style: OutlinedButton.styleFrom(side: BorderSide(color: cs.error)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
