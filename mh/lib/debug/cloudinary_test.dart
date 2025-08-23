import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryTest extends StatefulWidget {
  const CloudinaryTest({Key? key}) : super(key: key);

  @override
  State<CloudinaryTest> createState() => _CloudinaryTestState();
}

class _CloudinaryTestState extends State<CloudinaryTest> {
  String _status = 'Ready to test';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloudinary Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Environment Variables:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Cloud Name: ${dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? 'Not found'}'),
                    Text('Upload Preset: ${dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? 'Not found'}'),
                    Text('API Key: ${dotenv.env['CLOUDINARY_API_KEY'] != null ? 'Present' : 'Not found'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Status:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _testUploadPreset,
              child: _isLoading 
                ? const CircularProgressIndicator()
                : const Text('Test Upload Preset'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isLoading ? null : _createTestImage,
              child: const Text('Create & Test Image Upload'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testUploadPreset() async {
    setState(() {
      _isLoading = true;
      _status = 'Testing upload preset...';
    });

    try {
      final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
      final uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'];

      if (cloudName == null || uploadPreset == null) {
        setState(() {
          _status = 'Error: Environment variables not found';
          _isLoading = false;
        });
        return;
      }

      // Test if we can create CloudinaryPublic instance
      CloudinaryPublic(cloudName, uploadPreset, cache: false);
      
      setState(() {
        _status = 'CloudinaryPublic instance created successfully.\n'
                 'Cloud Name: $cloudName\n'
                 'Upload Preset: $uploadPreset\n\n'
                 'Now you need to:\n'
                 '1. Go to https://console.cloudinary.com/\n'
                 '2. Navigate to Settings > Upload presets\n'
                 '3. Create an UNSIGNED preset named "$uploadPreset"\n'
                 '4. Set folder to "pet_community"\n'
                 '5. Enable unique filename';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Error creating Cloudinary instance: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _createTestImage() async {
    setState(() {
      _isLoading = true;
      _status = 'Creating test image...';
    });

    try {
      // Create a simple test image file (1x1 pixel PNG)
      final testImageBytes = [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR chunk
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1 pixel
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0B, 0x49, 0x44, 0x41,
        0x54, 0x78, 0xDA, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82
      ];

      final tempDir = Directory.systemTemp;
      final testImagePath = '${tempDir.path}/test_image.png';
      final testImageFile = File(testImagePath);
      
      await testImageFile.writeAsBytes(testImageBytes);

      setState(() {
        _status = 'Test image created. Now testing upload...';
      });

      // Test upload
      final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
      final uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'];

      if (cloudName == null || uploadPreset == null) {
        setState(() {
          _status = 'Error: Environment variables not found';
          _isLoading = false;
        });
        return;
      }

      final cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

      try {
        final response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            testImageFile.path,
            folder: 'test',
            resourceType: CloudinaryResourceType.Image,
          ),
        );

        setState(() {
          _status = 'SUCCESS! Image uploaded to: ${response.secureUrl}\n\n'
                   'Your Cloudinary setup is working correctly!';
          _isLoading = false;
        });

        // Clean up test file
        await testImageFile.delete();
      } catch (uploadError) {
        setState(() {
          _status = 'Upload failed: $uploadError\n\n'
                   'This likely means your upload preset "$uploadPreset" '
                   'doesn\'t exist or isn\'t configured as UNSIGNED.\n\n'
                   'Please check your Cloudinary dashboard:\n'
                   '1. Go to Settings > Upload presets\n'
                   '2. Create preset named "$uploadPreset"\n'
                   '3. Set it as UNSIGNED\n'
                   '4. Set folder to "pet_community"';
          _isLoading = false;
        });

        // Clean up test file
        await testImageFile.delete();
      }
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isLoading = false;
      });
    }
  }
}
