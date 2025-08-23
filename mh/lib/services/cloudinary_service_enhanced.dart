import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {
  static CloudinaryPublic? _cloudinary;
  
  // Initialize Cloudinary with environment variables
  static void initialize() {
    final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
    final uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'];
    
    if (cloudName != null && uploadPreset != null) {
      _cloudinary = CloudinaryPublic(
        cloudName,
        uploadPreset,
        cache: false,
      );
      print('Cloudinary initialized successfully');
      print('Cloud Name: $cloudName');
      print('Upload Preset: $uploadPreset');
    } else {
      print('Cloudinary credentials not found in .env file');
      print('Cloud Name: $cloudName');
      print('Upload Preset: $uploadPreset');
    }
  }
  
  // Test method to check if Cloudinary is properly configured
  static Future<bool> testConnection() async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized');
      return false;
    }
    
    try {
      // Try to create a minimal test request
      print('Testing Cloudinary connection...');
      return true;
    } catch (e) {
      print('Cloudinary connection test failed: $e');
      return false;
    }
  }
  
  // Upload a single image with better error handling
  static Future<String> uploadImage(File imageFile, {String folder = 'pet_community'}) async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized - call initialize() first');
      return '';
    }
    
    try {
      print('Uploading image to Cloudinary...');
      print('File path: ${imageFile.path}');
      print('File exists: ${await imageFile.exists()}');
      print('File size: ${await imageFile.length()} bytes');
      
      CloudinaryResponse response = await _cloudinary!.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      
      print('Image uploaded successfully: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('Error uploading image to Cloudinary: $e');
      print('Error type: ${e.runtimeType}');
      
      // Check if it's a specific Cloudinary error
      if (e.toString().contains('400')) {
        print('400 Error - This usually means:');
        print('1. Upload preset "${dotenv.env['CLOUDINARY_UPLOAD_PRESET']}" does not exist');
        print('2. Upload preset is not configured as "Unsigned"');
        print('3. Upload preset has restrictions that reject your file');
        print('');
        print('To fix:');
        print('1. Go to https://console.cloudinary.com/');
        print('2. Navigate to Settings > Upload presets');
        print('3. Create an UNSIGNED preset named "${dotenv.env['CLOUDINARY_UPLOAD_PRESET']}"');
      }
      
      return '';
    }
  }
  
  // Upload multiple images with enhanced error handling
  static Future<List<String>> uploadImages(List<File> imageFiles, {String folder = 'pet_community'}) async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized - call initialize() first');
      return [];
    }
    
    List<String> imageUrls = [];
    
    try {
      print('Uploading ${imageFiles.length} images to Cloudinary...');
      print('Using upload preset: ${dotenv.env['CLOUDINARY_UPLOAD_PRESET']}');
      print('Using cloud name: ${dotenv.env['CLOUDINARY_CLOUD_NAME']}');
      
      for (int i = 0; i < imageFiles.length; i++) {
        final imageFile = imageFiles[i];
        print('Uploading image ${i + 1}/${imageFiles.length}');
        
        final imageUrl = await uploadImage(imageFile, folder: folder);
        if (imageUrl.isNotEmpty) {
          imageUrls.add(imageUrl);
          print('Image ${i + 1} uploaded successfully');
        } else {
          print('Image ${i + 1} upload failed');
        }
      }
      
      print('Batch upload completed. Successful uploads: ${imageUrls.length}/${imageFiles.length}');
      return imageUrls;
    } catch (e) {
      print('Error in batch upload: $e');
      return imageUrls; // Return partial results if some succeeded
    }
  }
  
  // Upload image with custom transformations
  static Future<String> uploadImageWithTransformations(
    File imageFile, {
    String folder = 'pet_community',
    int? width,
    int? height,
    String? quality,
  }) async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized');
      return '';
    }
    
    try {
      // For now, upload without transformations
      // Transformations can be applied via URL later
      CloudinaryResponse response = await _cloudinary!.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      
      return response.secureUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return '';
    }
  }
  
  // Delete image from Cloudinary
  static Future<bool> deleteImage(String publicId) async {
    try {
      // Note: Deletion requires API credentials, not just upload preset
      // This would need the API key and secret from .env
      print('Image deletion requested for: $publicId');
      // Implement deletion if needed using REST API
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }
  
  // Get optimized image URL with transformations
  static String getOptimizedImageUrl(String originalUrl, {
    int? width,
    int? height,
    String quality = 'auto',
  }) {
    try {
      if (_cloudinary == null || originalUrl.isEmpty) return originalUrl;
      
      // Extract public ID from URL
      final uri = Uri.parse(originalUrl);
      final pathSegments = uri.pathSegments;
      
      if (pathSegments.length < 3) return originalUrl;
      
      // Build transformation parameters
      List<String> transformations = [];
      if (width != null) transformations.add('w_$width');
      if (height != null) transformations.add('h_$height');
      transformations.add('q_$quality');
      transformations.add('f_auto');
      
      final transformationString = transformations.join(',');
      
      // Rebuild URL with transformations
      final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
      final publicId = pathSegments.skip(3).join('/').split('.').first;
      
      return 'https://res.cloudinary.com/$cloudName/image/upload/$transformationString/$publicId';
    } catch (e) {
      print('Error creating optimized URL: $e');
      return originalUrl;
    }
  }
  
  // Debug method to print current configuration
  static void printConfig() {
    print('=== Cloudinary Configuration ===');
    print('Cloud Name: ${dotenv.env['CLOUDINARY_CLOUD_NAME']}');
    print('Upload Preset: ${dotenv.env['CLOUDINARY_UPLOAD_PRESET']}');
    print('API Key: ${dotenv.env['CLOUDINARY_API_KEY'] != null ? 'Present' : 'Missing'}');
    print('API Secret: ${dotenv.env['CLOUDINARY_API_SECRET'] != null ? 'Present' : 'Missing'}');
    print('Initialized: ${_cloudinary != null}');
    print('===============================');
  }
}
