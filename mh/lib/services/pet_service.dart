import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/pet_profiles_screen.dart';

class PetService {
  static const String _petsKey = 'pets_data';

  // Save pets to local storage
  static Future<void> savePets(List<PetProfile> pets) async {
    final prefs = await SharedPreferences.getInstance();
    final petsJson = pets.map((pet) => pet.toJson()).toList();
    await prefs.setString(_petsKey, jsonEncode(petsJson));
  }

  // Load pets from local storage
  static Future<List<PetProfile>> loadPets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final petsString = prefs.getString(_petsKey);

      if (petsString == null || petsString.isEmpty) {
        return [];
      }

      final List<dynamic> petsJson = jsonDecode(petsString);
      return petsJson.map((json) => PetProfile.fromJson(json)).toList();
    } catch (e) {
      print('Error loading pets: $e');
      return [];
    }
  }

  // Add a new pet
  static Future<void> addPet(PetProfile pet) async {
    final pets = await loadPets();
    pets.add(pet);
    await savePets(pets);
  }

  // Update an existing pet
  static Future<void> updatePet(PetProfile updatedPet) async {
    final pets = await loadPets();
    final index = pets.indexWhere((pet) => pet.id == updatedPet.id);
    if (index != -1) {
      pets[index] = updatedPet;
      await savePets(pets);
    }
  }

  // Delete a pet
  static Future<void> deletePet(String petId) async {
    final pets = await loadPets();
    pets.removeWhere((pet) => pet.id == petId);
    await savePets(pets);
  }
}
