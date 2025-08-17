import 'package:flutter/material.dart';
import '../services/pet_service.dart';

class PetProfilesScreen extends StatefulWidget {
  const PetProfilesScreen({super.key});

  @override
  State<PetProfilesScreen> createState() => _PetProfilesScreenState();
}

class _PetProfilesScreenState extends State<PetProfilesScreen> {
  final List<PetProfile> _pets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    try {
      final pets = await PetService.loadPets();
      setState(() {
        _pets.clear();
        _pets.addAll(pets);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading pets: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePet(PetProfile pet, {bool isEdit = false}) async {
    try {
      if (isEdit) {
        await PetService.updatePet(pet);
        final index = _pets.indexWhere((p) => p.id == pet.id);
        if (index != -1) {
          setState(() {
            _pets[index] = pet;
          });
        }
      } else {
        await PetService.addPet(pet);
        setState(() {
          _pets.add(pet);
        });
      }
    } catch (e) {
      print('Error saving pet: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving pet: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deletePet(String petId) async {
    try {
      await PetService.deletePet(petId);
      setState(() {
        _pets.removeWhere((pet) => pet.id == petId);
      });
    } catch (e) {
      print('Error deleting pet: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting pet: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'My Pets',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Implement search functionality
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pets.isEmpty
          ? _buildEmptyState()
          : _buildPetsList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddPetDialog();
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.pets, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No pets added yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first pet to get started!',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              _showAddPetDialog();
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Pet', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pets.length,
      itemBuilder: (context, index) {
        final pet = _pets[index];
        return _buildPetCard(pet);
      },
    );
  }

  Widget _buildPetCard(PetProfile pet) {
    final daysUntilVet = pet.nextVetVisit.difference(DateTime.now()).inDays;
    final needsVetSoon = daysUntilVet <= 30;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          _showPetDetails(pet);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  // Pet avatar
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        pet.avatar,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Pet info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pet.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (needsVetSoon)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Vet Soon',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.orange[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${pet.breed} • ${pet.age} ${pet.age == 1 ? 'year' : 'years'} old',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              pet.gender == 'Male' ? Icons.male : Icons.female,
                              size: 16,
                              color: pet.gender == 'Male'
                                  ? Colors.blue
                                  : Colors.pink,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${pet.gender} • ${pet.weight} kg',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _showEditPetDialog(pet);
                          break;
                        case 'delete':
                          _showDeleteConfirmation(pet);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quick stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Last Vet Visit',
                      _formatDate(pet.lastVetVisit),
                      Icons.local_hospital,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Allergies',
                      pet.allergies.isEmpty
                          ? 'None'
                          : '${pet.allergies.length} known',
                      Icons.warning,
                      pet.allergies.isEmpty ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showPetDetails(PetProfile pet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            children: [
                              Text(
                                pet.avatar,
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pet.name,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${pet.breed} • ${pet.color}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Basic Info
                          _buildDetailSection('Basic Information', Icons.info, [
                            _buildDetailRow('Age', '${pet.age} years old'),
                            _buildDetailRow('Weight', '${pet.weight} kg'),
                            _buildDetailRow('Gender', pet.gender),
                            _buildDetailRow(
                              'Added',
                              _formatDate(pet.dateAdded),
                            ),
                          ]),
                          const SizedBox(height: 20),

                          // Health Info
                          _buildDetailSection(
                            'Health Information',
                            Icons.local_hospital,
                            [
                              _buildDetailRow(
                                'Last Vet Visit',
                                _formatDate(pet.lastVetVisit),
                              ),
                              _buildDetailRow(
                                'Next Vet Visit',
                                _formatDate(pet.nextVetVisit),
                              ),
                              _buildDetailRow(
                                'Allergies',
                                pet.allergies.isEmpty
                                    ? 'None'
                                    : pet.allergies.join(', '),
                              ),
                              _buildDetailRow(
                                'Medications',
                                pet.medications.isEmpty
                                    ? 'None'
                                    : pet.medications
                                          .map(
                                            (med) =>
                                                '${med.name} (${med.frequency})',
                                          )
                                          .join(', '),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Vaccinations
                          _buildDetailSection(
                            'Vaccinations',
                            Icons.vaccines,
                            pet.vaccinations
                                .map((vac) => _buildVaccinationRow(vac))
                                .toList(),
                          ),
                          const SizedBox(height: 20),

                          // Medications
                          _buildDetailSection(
                            'Current Medications',
                            Icons.medication,
                            pet.medications.isEmpty
                                ? [const Text('No current medications')]
                                : pet.medications
                                      .map((med) => _buildMedicationRow(med))
                                      .toList(),
                          ),
                          const SizedBox(height: 20),

                          // Veterinarian Info
                          if (pet.veterinarianName.isNotEmpty ||
                              pet.veterinarianPhone.isNotEmpty)
                            _buildDetailSection(
                              'Veterinarian',
                              Icons.local_hospital,
                              [
                                if (pet.veterinarianName.isNotEmpty)
                                  _buildDetailRow('Name', pet.veterinarianName),
                                if (pet.veterinarianPhone.isNotEmpty)
                                  _buildDetailRow(
                                    'Phone',
                                    pet.veterinarianPhone,
                                  ),
                              ],
                            ),

                          if (pet.veterinarianName.isNotEmpty ||
                              pet.veterinarianPhone.isNotEmpty)
                            const SizedBox(height: 20),

                          // Additional Info
                          _buildDetailSection(
                            'Additional Information',
                            Icons.info_outline,
                            [
                              if (pet.microchipNumber.isNotEmpty)
                                _buildDetailRow(
                                  'Microchip',
                                  pet.microchipNumber,
                                ),
                              if (pet.healthNotes.isNotEmpty)
                                _buildDetailRow(
                                  'Health Notes',
                                  pet.healthNotes,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailSection(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationRow(Vaccination vaccination) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                vaccination.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Given',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Given: ${_formatDate(vaccination.date)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          if (vaccination.nextDue != null) ...[
            Text(
              'Next due: ${_formatDate(vaccination.nextDue!)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
          if (vaccination.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              vaccination.notes,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMedicationRow(Medication medication) {
    final isActive =
        medication.endDate == null ||
        medication.endDate!.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  medication.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isActive ? 'Active' : 'Completed',
                  style: TextStyle(
                    color: isActive ? Colors.blue[700] : Colors.grey[700],
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Dosage: ${medication.dosage}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          Text(
            'Frequency: ${medication.frequency}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          Text(
            'Started: ${_formatDate(medication.startDate)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          if (medication.endDate != null)
            Text(
              'Ends: ${_formatDate(medication.endDate!)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          if (medication.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              medication.notes,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 30) {
      return '$difference days ago';
    } else if (difference < 365) {
      final months = (difference / 30).round();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showAddPetDialog() {
    _showPetForm();
  }

  void _showEditPetDialog(PetProfile pet) {
    _showPetForm(pet: pet);
  }

  void _showPetForm({PetProfile? pet}) {
    showDialog(
      context: context,
      builder: (context) => _PetFormDialog(
        pet: pet,
        onSave: (newPet) async {
          await _savePet(newPet, isEdit: pet != null);
        },
      ),
    );
  }

  void _showDeleteConfirmation(PetProfile pet) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Pet'),
        content: Text(
          'Are you sure you want to delete ${pet.name}\'s profile?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deletePet(pet.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class PetProfile {
  final String id;
  final String name;
  final String type;
  final String breed;
  final int age;
  final double weight;
  final String gender;
  final String color;
  final DateTime dateAdded;
  final List<String> allergies;
  final List<Medication> medications;
  final DateTime lastVetVisit;
  final DateTime nextVetVisit;
  final List<Vaccination> vaccinations;
  final String avatar;
  final String healthNotes;
  final String microchipNumber;
  final String veterinarianName;
  final String veterinarianPhone;

  PetProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.weight,
    required this.gender,
    required this.color,
    required this.dateAdded,
    required this.allergies,
    required this.medications,
    required this.lastVetVisit,
    required this.nextVetVisit,
    required this.vaccinations,
    required this.avatar,
    this.healthNotes = '',
    this.microchipNumber = '',
    this.veterinarianName = '',
    this.veterinarianPhone = '',
  });

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'breed': breed,
      'age': age,
      'weight': weight,
      'gender': gender,
      'color': color,
      'dateAdded': dateAdded.millisecondsSinceEpoch,
      'allergies': allergies,
      'medications': medications.map((med) => med.toJson()).toList(),
      'lastVetVisit': lastVetVisit.millisecondsSinceEpoch,
      'nextVetVisit': nextVetVisit.millisecondsSinceEpoch,
      'vaccinations': vaccinations.map((vac) => vac.toJson()).toList(),
      'avatar': avatar,
      'healthNotes': healthNotes,
      'microchipNumber': microchipNumber,
      'veterinarianName': veterinarianName,
      'veterinarianPhone': veterinarianPhone,
    };
  }

  factory PetProfile.fromJson(Map<String, dynamic> json) {
    return PetProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'Dog',
      breed: json['breed'] ?? '',
      age: json['age'] ?? 0,
      weight: (json['weight'] ?? 0.0).toDouble(),
      gender: json['gender'] ?? 'Male',
      color: json['color'] ?? '',
      dateAdded: DateTime.fromMillisecondsSinceEpoch(
        json['dateAdded'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: (json['medications'] as List<dynamic>? ?? [])
          .map((medJson) => Medication.fromJson(medJson))
          .toList(),
      lastVetVisit: DateTime.fromMillisecondsSinceEpoch(
        json['lastVetVisit'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      nextVetVisit: DateTime.fromMillisecondsSinceEpoch(
        json['nextVetVisit'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      vaccinations: (json['vaccinations'] as List<dynamic>? ?? [])
          .map((vacJson) => Vaccination.fromJson(vacJson))
          .toList(),
      avatar: json['avatar'] ?? '🐕',
      healthNotes: json['healthNotes'] ?? '',
      microchipNumber: json['microchipNumber'] ?? '',
      veterinarianName: json['veterinarianName'] ?? '',
      veterinarianPhone: json['veterinarianPhone'] ?? '',
    );
  }
}

class Vaccination {
  final String name;
  final DateTime date;
  final DateTime? nextDue;
  final String notes;

  Vaccination(this.name, this.date, {this.nextDue, this.notes = ''});

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'date': date.millisecondsSinceEpoch,
      'nextDue': nextDue?.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      json['name'] ?? '',
      DateTime.fromMillisecondsSinceEpoch(
        json['date'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      nextDue: json['nextDue'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['nextDue'])
          : null,
      notes: json['notes'] ?? '',
    );
  }
}

class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final String notes;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.notes = '',
  });

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate?.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? 'Daily',
      startDate: DateTime.fromMillisecondsSinceEpoch(
        json['startDate'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      endDate: json['endDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['endDate'])
          : null,
      notes: json['notes'] ?? '',
    );
  }
}

class _PetFormDialog extends StatefulWidget {
  final PetProfile? pet;
  final Function(PetProfile) onSave;

  const _PetFormDialog({this.pet, required this.onSave});

  @override
  State<_PetFormDialog> createState() => _PetFormDialogState();
}

class _PetFormDialogState extends State<_PetFormDialog>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  // Basic Info Controllers
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  final _colorController = TextEditingController();
  final _microchipController = TextEditingController();
  final _healthNotesController = TextEditingController();

  // Vet Info Controllers
  final _vetNameController = TextEditingController();
  final _vetPhoneController = TextEditingController();

  // Form State
  String _selectedType = 'Dog';
  String _selectedGender = 'Male';
  String _selectedAvatar = '🐕';
  DateTime _lastVetVisit = DateTime.now().subtract(const Duration(days: 90));
  DateTime _nextVetVisit = DateTime.now().add(const Duration(days: 180));

  // Lists
  List<String> _allergies = [];
  List<Medication> _medications = [];
  List<Vaccination> _vaccinations = [];

  final List<String> _avatars = [
    '🐕',
    '🐶',
    '🐱',
    '🐈',
    '🐰',
    '🐹',
    '🐦',
    '🐠',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeData();
  }

  void _initializeData() {
    if (widget.pet != null) {
      final pet = widget.pet!;
      _nameController.text = pet.name;
      _breedController.text = pet.breed;
      _weightController.text = pet.weight.toString();
      _ageController.text = pet.age.toString();
      _colorController.text = pet.color;
      _microchipController.text = pet.microchipNumber;
      _healthNotesController.text = pet.healthNotes;
      _vetNameController.text = pet.veterinarianName;
      _vetPhoneController.text = pet.veterinarianPhone;
      _selectedType = pet.type;
      _selectedGender = pet.gender;
      _selectedAvatar = pet.avatar;
      _lastVetVisit = pet.lastVetVisit;
      _nextVetVisit = pet.nextVetVisit;
      _allergies = List.from(pet.allergies);
      _medications = List.from(pet.medications);
      _vaccinations = List.from(pet.vaccinations);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _colorController.dispose();
    _microchipController.dispose();
    _healthNotesController.dispose();
    _vetNameController.dispose();
    _vetPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.pet == null
                          ? 'Add New Pet'
                          : 'Edit ${widget.pet!.name}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Tabs
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Theme.of(context).colorScheme.primary,
              tabs: const [
                Tab(text: 'Basic', icon: Icon(Icons.pets, size: 16)),
                Tab(
                  text: 'Health',
                  icon: Icon(Icons.health_and_safety, size: 16),
                ),
                Tab(
                  text: 'Medical',
                  icon: Icon(Icons.medical_services, size: 16),
                ),
                Tab(
                  text: 'Vet Info',
                  icon: Icon(Icons.local_hospital, size: 16),
                ),
              ],
            ),

            // Tab Content
            Expanded(
              child: Form(
                key: _formKey,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBasicInfoTab(),
                    _buildHealthTab(),
                    _buildMedicalTab(),
                    _buildVetInfoTab(),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _savePet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      widget.pet == null ? 'Add Pet' : 'Save Changes',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar Selection
          const Text(
            'Choose Avatar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _avatars.map((avatar) {
              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = avatar),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _selectedAvatar == avatar
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(25),
                    border: _selectedAvatar == avatar
                        ? Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(avatar, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Basic Information
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Pet Name *',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value?.trim().isEmpty ?? true ? 'Please enter a name' : null,
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Type *',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      [
                            'Dog',
                            'Cat',
                            'Bird',
                            'Fish',
                            'Rabbit',
                            'Hamster',
                            'Other',
                          ]
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() => _selectedType = value!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Gender *',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Male', 'Female']
                      .map(
                        (gender) => DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedGender = value!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _breedController,
            decoration: const InputDecoration(
              labelText: 'Breed *',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value?.trim().isEmpty ?? true ? 'Please enter a breed' : null,
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _colorController,
            decoration: const InputDecoration(
              labelText: 'Color',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'Age (years) *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true)
                      return 'Please enter age';
                    if (int.tryParse(value!) == null)
                      return 'Please enter a valid number';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _weightController,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg) *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true)
                      return 'Please enter weight';
                    if (double.tryParse(value!) == null)
                      return 'Please enter a valid number';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _microchipController,
            decoration: const InputDecoration(
              labelText: 'Microchip Number',
              border: OutlineInputBorder(),
              helperText: 'Optional: 15-digit microchip number',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Health Notes
          TextFormField(
            controller: _healthNotesController,
            decoration: const InputDecoration(
              labelText: 'Health Notes',
              border: OutlineInputBorder(),
              helperText: 'Any health conditions, observations, or notes',
            ),
            maxLines: 4,
          ),
          const SizedBox(height: 24),

          // Allergies Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Allergies',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                onPressed: _addAllergy,
                icon: const Icon(Icons.add_circle),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_allergies.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'No allergies recorded',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...List.generate(_allergies.length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _allergies[index],
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeAllergy(index),
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),

          // Vet Visit Dates
          const Text(
            'Veterinary Visits',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectLastVetVisit(),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Last Vet Visit',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_lastVetVisit.day}/${_lastVetVisit.month}/${_lastVetVisit.year}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () => _selectNextVetVisit(),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Next Vet Visit',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_nextVetVisit.day}/${_nextVetVisit.month}/${_nextVetVisit.year}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Medications Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Medications',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                onPressed: _addMedication,
                icon: const Icon(Icons.add_circle),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_medications.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'No medications recorded',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...List.generate(_medications.length, (index) {
              final med = _medications[index];
              final isActive =
                  med.endDate == null || med.endDate!.isAfter(DateTime.now());

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isActive
                        ? Colors.blue.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            med.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive ? Colors.blue : Colors.grey,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isActive ? 'Active' : 'Completed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removeMedication(index),
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    Text('${med.dosage} - ${med.frequency}'),
                    if (med.notes.isNotEmpty)
                      Text(
                        med.notes,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),

          // Vaccinations Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vaccinations',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                onPressed: _addVaccination,
                icon: const Icon(Icons.add_circle),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_vaccinations.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'No vaccinations recorded',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...List.generate(_vaccinations.length, (index) {
              final vac = _vaccinations[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vac.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Given: ${vac.date.day}/${vac.date.month}/${vac.date.year}',
                          ),
                          if (vac.nextDue != null)
                            Text(
                              'Next: ${vac.nextDue!.day}/${vac.nextDue!.month}/${vac.nextDue!.year}',
                            ),
                          if (vac.notes.isNotEmpty)
                            Text(
                              vac.notes,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeVaccination(index),
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildVetInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Veterinarian Information',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _vetNameController,
            decoration: const InputDecoration(
              labelText: 'Veterinarian Name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _vetPhoneController,
            decoration: const InputDecoration(
              labelText: 'Veterinarian Phone',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  void _addAllergy() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Add Allergy'),
          content: TextFormField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Allergy',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _allergies.add(controller.text.trim());
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _removeAllergy(int index) {
    setState(() {
      _allergies.removeAt(index);
    });
  }

  void _addMedication() {
    showDialog(
      context: context,
      builder: (context) => _MedicationDialog(
        onSave: (medication) {
          setState(() {
            _medications.add(medication);
          });
        },
      ),
    );
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  void _addVaccination() {
    showDialog(
      context: context,
      builder: (context) => _VaccinationDialog(
        onSave: (vaccination) {
          setState(() {
            _vaccinations.add(vaccination);
          });
        },
      ),
    );
  }

  void _removeVaccination(int index) {
    setState(() {
      _vaccinations.removeAt(index);
    });
  }

  Future<void> _selectLastVetVisit() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _lastVetVisit,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _lastVetVisit = date;
      });
    }
  }

  Future<void> _selectNextVetVisit() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _nextVetVisit,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 1095)), // 3 years
    );
    if (date != null) {
      setState(() {
        _nextVetVisit = date;
      });
    }
  }

  void _savePet() async {
    if (_formKey.currentState!.validate()) {
      final newPet = PetProfile(
        id: widget.pet?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        type: _selectedType,
        breed: _breedController.text.trim(),
        age: int.parse(_ageController.text),
        weight: double.parse(_weightController.text),
        gender: _selectedGender,
        color: _colorController.text.trim(),
        dateAdded: widget.pet?.dateAdded ?? DateTime.now(),
        allergies: _allergies,
        medications: _medications,
        lastVetVisit: _lastVetVisit,
        nextVetVisit: _nextVetVisit,
        vaccinations: _vaccinations,
        avatar: _selectedAvatar,
        healthNotes: _healthNotesController.text.trim(),
        microchipNumber: _microchipController.text.trim(),
        veterinarianName: _vetNameController.text.trim(),
        veterinarianPhone: _vetPhoneController.text.trim(),
      );

      await widget.onSave(newPet);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}

// Medication Dialog
class _MedicationDialog extends StatefulWidget {
  final Function(Medication) onSave;

  const _MedicationDialog({required this.onSave});

  @override
  State<_MedicationDialog> createState() => _MedicationDialogState();
}

class _MedicationDialogState extends State<_MedicationDialog> {
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();
  String _frequency = 'Daily';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Medication'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medication Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage',
                border: OutlineInputBorder(),
                helperText: 'e.g., 1 tablet, 5ml, etc.',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: ['Daily', 'Twice daily', 'Weekly', 'Monthly', 'As needed']
                  .map(
                    (freq) => DropdownMenuItem(value: freq, child: Text(freq)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _frequency = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.trim().isNotEmpty &&
                _dosageController.text.trim().isNotEmpty) {
              widget.onSave(
                Medication(
                  name: _nameController.text.trim(),
                  dosage: _dosageController.text.trim(),
                  frequency: _frequency,
                  startDate: _startDate,
                  endDate: _endDate,
                  notes: _notesController.text.trim(),
                ),
              );
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

// Vaccination Dialog
class _VaccinationDialog extends StatefulWidget {
  final Function(Vaccination) onSave;

  const _VaccinationDialog({required this.onSave});

  @override
  State<_VaccinationDialog> createState() => _VaccinationDialogState();
}

class _VaccinationDialogState extends State<_VaccinationDialog> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _givenDate = DateTime.now();
  DateTime? _nextDue;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Vaccination'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Vaccination Name',
                border: OutlineInputBorder(),
                helperText: 'e.g., Rabies, DHPP, FVRCP',
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _givenDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _givenDate = date);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Date Given'),
                    Text(
                      '${_givenDate.day}/${_givenDate.month}/${_givenDate.year}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate:
                      _nextDue ?? DateTime.now().add(const Duration(days: 365)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 1095)),
                );
                if (date != null) setState(() => _nextDue = date);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Next Due (optional)'),
                    Text(
                      _nextDue != null
                          ? '${_nextDue!.day}/${_nextDue!.month}/${_nextDue!.year}'
                          : 'Not set',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.trim().isNotEmpty) {
              widget.onSave(
                Vaccination(
                  _nameController.text.trim(),
                  _givenDate,
                  nextDue: _nextDue,
                  notes: _notesController.text.trim(),
                ),
              );
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
