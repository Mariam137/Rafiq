import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> requestCameraPermission() async {
    var status = await Permission.camera.status;
    
    if (status.isDenied) {
      status = await Permission.camera.request();
    }
    
    if (status.isPermanentlyDenied) {
      // Open app settings if permission is permanently denied
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }
  
  static Future<bool> requestStoragePermission() async {
    var status = await Permission.storage.status;
    
    if (status.isDenied) {
      status = await Permission.storage.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }
  
  static Future<bool> requestPhotosPermission() async {
    var status = await Permission.photos.status;
    
    if (status.isDenied) {
      status = await Permission.photos.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }
  
  static Future<bool> requestAllImagePermissions() async {
    // For Android 13+ we need to request media permissions
    final cameraGranted = await requestCameraPermission();
    final photosGranted = await requestPhotosPermission();
    
    return cameraGranted && photosGranted;
  }
}
