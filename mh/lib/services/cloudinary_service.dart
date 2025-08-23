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
    } else {
      print('Cloudinary credentials not found in .env file');
    }
  }
  
  // Upload a single image
  static Future<String> uploadImage(File imageFile, {String folder = 'pet_community'}) async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized');
      return '';
    }
    
    try {
      print('Uploading image to Cloudinary...');
      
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
      return '';
    }
  }
  
  // Upload multiple images
  static Future<List<String>> uploadImages(List<File> imageFiles, {String folder = 'pet_community'}) async {
    if (_cloudinary == null) {
      print('Cloudinary not initialized');
      return [];
    }
    
    List<String> imageUrls = [];
    
    try {
      print('Uploading ${imageFiles.length} images to Cloudinary...');
      
      for (int i = 0; i < imageFiles.length; i++) {
        final imageFile = imageFiles[i];
        print('Uploading image ${i + 1}/${imageFiles.length}');
        
        CloudinaryResponse response = await _cloudinary!.uploadFile(
          CloudinaryFile.fromFile(
            imageFile.path,
            folder: '$folder/${DateTime.now().year}/${DateTime.now().month}',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
        
        imageUrls.add(response.secureUrl);
        print('Image ${i + 1} uploaded: ${response.secureUrl}');
      }
      
      print('All images uploaded successfully. Total: ${imageUrls.length}');
      return imageUrls;
    } catch (e) {
      print('Error uploading images to Cloudinary: $e');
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
}
