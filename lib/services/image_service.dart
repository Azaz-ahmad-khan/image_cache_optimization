import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageService {
  ImagePicker imagePicker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String id = '';

  Future<File?> pickImageFromGallery() async {
    try {
      final image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );
      if (image != null) {
        return File(image.path);
      } else {
        throw Exception('Could Not Pick Image');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<File?> pickImageFromCamera() async {
    try {
      final image = await imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );
      if (image != null) {
        return File(image.path);
      } else {
        throw Exception('Could Not Pick Image');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<File?> compressImage(File image) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath =
          '${dir.path}/compressed/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final result = await FlutterImageCompress.compressAndGetFile(
        image.absolute.path,
        targetPath,
        quality: 70,
        minWidth: 800,
        minHeight: 800,
      );
      if (result == null) return null;
      return File(result.path);
    } catch (e) {
      debugPrint('failed to compress file');
      return image;
    }
  }

  Future<File?> compressTothumbnail(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath =
          '${dir.path}/thumbnail/${DateTime.now().millisecondsSinceEpoch}';
      final thumbnail = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 100,
        minHeight: 200,
        minWidth: 200,
      );
      if (thumbnail == null) return null;
      return File(thumbnail.path);
    } catch (e) {
      print('failed to generate thumbnail');
      return file;
    }
  }

  Future<List<String>> uploadToStorage(File file) async {
    try {
      Uuid uid = Uuid();
      id = uid.v1();
      final fileToBeUploaded = await compressImage(file) ?? file;
      final thumbnailToBeUploaded = await compressTothumbnail(file) ?? file;
      final storageRef = _storage.ref();
      final imageRef = storageRef.child('images/$id.jpg');
      final thumbnailRef = storageRef.child('thumbnails/$id.jpg');
      final uploadtask = imageRef.putFile(fileToBeUploaded);
      final uploadtask2 = thumbnailRef.putFile(thumbnailToBeUploaded);

      final completed = await uploadtask.whenComplete(() {});
      final completed2 = await uploadtask2.whenComplete(() {});
      final downlodUrl = await completed.ref.getDownloadURL();
      final downloadUrl2 = await completed2.ref.getDownloadURL();
      return [downlodUrl, downloadUrl2];
    } on FirebaseException catch (e) {
      throw Exception(e.code);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> uploadToFirestore(File file) async {
    try {
      final uploadTostorage = await uploadToStorage(file);
      await _firestore.collection('Pictures').doc(id).set({
        'imageUrl': uploadTostorage[0],
        'thumbnailUrl': uploadTostorage[1],
        'uploadedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('failed to upload to storage');
    }
  }

  Stream<List<Map<String, dynamic>>> getImagesList() {
    try {
      return _firestore.collection('Pictures').snapshots().map((snapshot) {
        return snapshot.docs.map((doc) {
          return doc.data();
        }).toList();
      });
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Add this method to your existing ImageService class
  Future<Map<String, dynamic>> fetchImagesPaginated({
    required int limit,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('Pictures')
          .orderBy('uploadedAt', descending: true)
          // ) // consistent ordering required
          .limit(limit);

      // If we have a cursor, start after the last doc from previous batch
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();

      return {
        'images': snapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList(),
        // Save the last DocumentSnapshot — NOT just the data — for the next cursor
        'lastDocument': snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      };
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
