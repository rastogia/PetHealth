import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/pet.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class AddPetScreen extends ConsumerStatefulWidget {
  const AddPetScreen({super.key, this.petId});

  final String? petId;

  @override
  ConsumerState<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends ConsumerState<AddPetScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  String _species = 'Dog';
  PetSex _sex = PetSex.unknown;
  bool _sterilized = false;
  DateTime? _dob;
  String? _photoPath;
  bool _saving = false;

  static const _speciesOptions = ['Dog', 'Cat', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.petId != null) _loadPet();
  }

  Future<void> _loadPet() async {
    final pet = await ref.read(petRepositoryProvider).getById(widget.petId!);
    if (pet == null || !mounted) return;
    _nameController.text = pet.name;
    _breedController.text = pet.breed ?? '';
    _weightController.text = pet.weightCurrent?.toString() ?? '';
    setState(() {
      _species = pet.species;
      _sex = pet.sex;
      _sterilized = pet.sterilized;
      _dob = pet.dateOfBirth;
      _photoPath = pet.photoPath;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _pickDob() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _dob = date);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);
    final userId = ref.read(authProvider).userId!;
    final repo = ref.read(petRepositoryProvider);
    final weight = double.tryParse(_weightController.text.trim());

    if (widget.petId != null) {
      final existing = await repo.getById(widget.petId!);
      if (existing != null) {
        await repo.save(existing.copyWith(
          name: name,
          species: _species,
          breed: _breedController.text.trim().isEmpty ? null : _breedController.text.trim(),
          dateOfBirth: _dob,
          sex: _sex,
          sterilized: _sterilized,
          weightCurrent: weight,
          photoPath: _photoPath,
        ));
      }
    } else {
      await repo.create(
        userId: userId,
        name: name,
        species: _species,
        breed: _breedController.text.trim().isEmpty ? null : _breedController.text.trim(),
        dateOfBirth: _dob,
        sex: _sex,
        sterilized: _sterilized,
        weightCurrent: weight,
        photoPath: _photoPath,
      );
    }

    ref.invalidate(petsProvider);
    if (ref.read(cloudBackupEnabledProvider)) {
      await ref.read(supabaseSyncServiceProvider).syncPets(userId);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.petId != null;

    return AppScaffold(
      title: isEdit ? 'Edit pet' : 'Add pet',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                children: [
                  _photoPath != null
                      ? CircleAvatar(
                          radius: 48,
                          backgroundImage: FileImage(File(_photoPath!)),
                        )
                      : const PetAvatar(size: 96),
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 16,
                      child: Icon(Icons.camera_alt, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name *'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _species,
            decoration: const InputDecoration(labelText: 'Species'),
            items: _speciesOptions
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _species = v ?? 'Dog'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _breedController,
            decoration: const InputDecoration(labelText: 'Breed'),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date of birth'),
            subtitle: Text(_dob != null
                ? '${_dob!.day}/${_dob!.month}/${_dob!.year}'
                : 'Not set'),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickDob,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<PetSex>(
            value: _sex,
            decoration: const InputDecoration(labelText: 'Sex'),
            items: PetSex.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (v) => setState(() => _sex = v ?? PetSex.unknown),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sterilized'),
            value: _sterilized,
            onChanged: (v) => setState(() => _sterilized = v),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Current weight (kg)',
              suffixText: 'kg',
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving...' : (isEdit ? 'Save changes' : 'Add pet')),
          ),
        ],
      ),
    );
  }
}
