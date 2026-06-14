import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_optimization_app/services/image_service.dart';

class AddImageViewModel extends ChangeNotifier {
  ImageService imageService = ImageService();
  File? file;
  String? errorMessage;
  bool isLoading = false;

  Future<File?> pickImageGallery() async {
    try {
      file = await imageService.pickImageFromGallery();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<File?> pickImageCamera() async {
    try {
      file = await imageService.pickImageFromCamera();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> uploadImage() async {
    isLoading = true;
    notifyListeners();
    try {
      if (file == null) errorMessage = 'no Image Selected';

      await imageService.uploadToFirestore(file!);
      removeImage();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void removeImage() {
    file = null;
    notifyListeners();
  }
}
