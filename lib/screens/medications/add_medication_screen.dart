import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/medication_provider.dart';
import '../../models/medication.dart';
import '../../core/app_colors.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _nameController    = TextEditingController();
  final _dosageController  = TextEditingController();
  final List<String> _times = [];
  String _frequency        = 'Günde 1 kez';

  final List<String> _frequencies = [
    'Günde 1 kez',
    'Günde 2 kez',
    'Günde 3 kez',
    'Haftada 1 kez',
    'Gerektiğinde',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _times.add('${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
      });
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İlaç adı boş olamaz')),
      );
      return;
    }

    final med = Medication(
      id:        const Uuid().v4(),
      name:      _nameController.text.trim(),
      dosage:    _dosageController.text.trim(),
      frequency: _frequency,
      times:     _times,
    );

    final success = await context
        .read<MedicationProvider>()
        .addMedication(med);

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<MedicationProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('İlaç Ekle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'İlaç Adı'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Doz (örn: 500mg)',
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kullanım Sıklığı',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: const InputDecoration(),
              items: _frequencies
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (val) => setState(() => _frequency = val!),
            ),
            const SizedBox(height: 24),
            const Text(
              'Hatırlatıcı Saatleri',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ..._times.map((t) => Chip(
                  label: Text(t),
                  onDeleted: () => setState(() => _times.remove(t)),
                  backgroundColor: AppColors.cardBg,
                )),
                ActionChip(
                  label: const Text('+ Saat Ekle'),
                  onPressed: _pickTime,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                ),
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : ElevatedButton(
                      onPressed: _save,
                      child: const Text('Kaydet'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}