import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload une image et retourne l'URL
  Future<String> uploadProjectImage(XFile imageFile, String projectId) async {
    try {
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      final Reference ref = _storage.ref().child('projects/$projectId/$fileName');
      
      final File file = File(imageFile.path);
      final UploadTask uploadTask = ref.putFile(file);
      
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Erreur lors de l\'upload: $e');
    }
  }

  /// Upload plusieurs images
  Future<List<String>> uploadMultipleImages(List<XFile> images, String projectId) async {
    final List<String> urls = [];
    
    for (final image in images) {
      try {
        final url = await uploadProjectImage(image, projectId);
        urls.add(url);
      } catch (e) {
        print('Erreur upload image: $e');
      }
    }
    
    return urls;
  }

  /// Supprimer une image
  Future<void> deleteImage(String imageUrl) async {
    try {
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      print('Erreur suppression image: $e');
    }
  }
}
