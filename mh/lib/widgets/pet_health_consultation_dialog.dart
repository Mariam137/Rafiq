import 'package:flutter/material.dart';
import 'package:mh/services/ai_assistant_service.dart';

class PetHealthConsultationDialog extends StatefulWidget {
  const PetHealthConsultationDialog({super.key});

  @override
  State<PetHealthConsultationDialog> createState() =>
      _PetHealthConsultationDialogState();
}

class _PetHealthConsultationDialogState
    extends State<PetHealthConsultationDialog> {
  final _formKey = GlobalKey<FormState>();
  final AIAssistantService _aiService = AIAssistantService();

  String? _petType;
  String? _petAge;
  String? _petBreed;
  String? _concernType;
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _additionalInfoController =
      TextEditingController();

  bool _isLoading = false;
  String? _aiResponse;

  final List<String> _petTypes = [
    'Dog',
    'Cat',
    'Bird',
    'Rabbit',
    'Hamster',
    'Guinea Pig',
    'Fish',
    'Reptile',
    'Other',
  ];

  final List<String> _ageRanges = [
    'Puppy/Kitten (0-1 year)',
    'Young Adult (1-3 years)',
    'Adult (3-7 years)',
    'Senior (7+ years)',
  ];

  final List<String> _concernTypes = [
    'General Health Question',
    'Behavioral Issue',
    'Nutrition/Diet',
    'Exercise/Activity',
    'Symptoms/Illness',
    'Grooming/Hygiene',
    'Training',
    'Preventive Care',
    'Emergency Guidance',
  ];

  Future<void> _getAIConsultation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _aiResponse = null;
    });

    try {
      final consultationPrompt =
          '''
Pet Consultation Request:

Pet Information:
- Type: $_petType
- Age: $_petAge
- Breed: ${_petBreed?.isNotEmpty == true ? _petBreed : 'Not specified'}

Concern Type: $_concernType

Symptoms/Issues:
${_symptomsController.text}

Additional Information:
${_additionalInfoController.text.isNotEmpty ? _additionalInfoController.text : 'None provided'}

Please provide a comprehensive response that includes:
1. Assessment of the situation
2. Immediate care recommendations if applicable
3. When to seek veterinary care
4. Preventive measures for the future
5. Any specific considerations for this type and age of pet

If this appears to be an emergency situation, please emphasize the need for immediate veterinary attention.
''';

      final response = await _aiService.sendMessage(consultationPrompt);

      setState(() {
        _aiResponse = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _aiResponse =
            'I apologize, but I encountered an error processing your consultation. Please try again or consult with a veterinarian directly for your pet care concerns.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600, maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.pets, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Pet Health Consultation',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_aiResponse == null) ...[
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pet Type
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Pet Type *',
                            border: OutlineInputBorder(),
                          ),
                          value: _petType,
                          items: _petTypes
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _petType = value),
                          validator: (value) =>
                              value == null ? 'Please select pet type' : null,
                        ),
                        const SizedBox(height: 16),

                        // Pet Age
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Pet Age *',
                            border: OutlineInputBorder(),
                          ),
                          value: _petAge,
                          items: _ageRanges
                              .map(
                                (age) => DropdownMenuItem(
                                  value: age,
                                  child: Text(age),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _petAge = value),
                          validator: (value) =>
                              value == null ? 'Please select pet age' : null,
                        ),
                        const SizedBox(height: 16),

                        // Pet Breed (Optional)
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Breed (Optional)',
                            border: OutlineInputBorder(),
                            hintText: 'e.g., Golden Retriever, Persian Cat',
                          ),
                          onChanged: (value) => _petBreed = value,
                        ),
                        const SizedBox(height: 16),

                        // Concern Type
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Type of Concern *',
                            border: OutlineInputBorder(),
                          ),
                          value: _concernType,
                          items: _concernTypes
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _concernType = value),
                          validator: (value) => value == null
                              ? 'Please select concern type'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Symptoms/Issues
                        TextFormField(
                          controller: _symptomsController,
                          decoration: const InputDecoration(
                            labelText: 'Describe the issue or question *',
                            border: OutlineInputBorder(),
                            hintText:
                                'Provide detailed description of symptoms, behaviors, or questions...',
                          ),
                          maxLines: 4,
                          validator: (value) => value?.isEmpty ?? true
                              ? 'Please describe the issue'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Additional Information
                        TextFormField(
                          controller: _additionalInfoController,
                          decoration: const InputDecoration(
                            labelText: 'Additional Information (Optional)',
                            border: OutlineInputBorder(),
                            hintText:
                                'Any other relevant details about your pet\'s health, diet, environment, etc.',
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _getAIConsultation,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Analyzing...'),
                          ],
                        )
                      : const Text('Get AI Consultation'),
                ),
              ),
            ] else ...[
              // Show AI Response
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.smart_toy, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'AI Consultation Result',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(_aiResponse!),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.amber.withOpacity(0.3),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info, color: Colors.amber, size: 20),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'This consultation is for informational purposes only. Always consult with a qualified veterinarian for professional medical advice.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _aiResponse = null;
                          _formKey.currentState?.reset();
                          _symptomsController.clear();
                          _additionalInfoController.clear();
                          _petType = null;
                          _petAge = null;
                          _petBreed = null;
                          _concernType = null;
                        });
                      },
                      child: const Text('New Consultation'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }
}
