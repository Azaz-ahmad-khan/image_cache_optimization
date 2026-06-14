import 'package:flutter/material.dart';
import 'package:image_optimization_app/views/add_images/add_image_view_model.dart';
import 'package:provider/provider.dart';

class AddImage extends StatefulWidget {
  const AddImage({super.key});

  @override
  State<AddImage> createState() => _AddImageState();
}

class _AddImageState extends State<AddImage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AddImageViewModel>(
        builder: (context, vM, child) {
          return SafeArea(
            child: Column(
              children: [
                Text('Add Image'),
                SizedBox(height: 20),
                if (vM.errorMessage != null) ...[
                  Container(
                    child: Text(
                      vM.errorMessage!,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: InkWell(
                    onTap: () async {
                      await _showImageSourceDialog(context, vM);
                    },
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.grey.shade200,
                      ),
                      child: vM.file == null
                          ? Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.upload, size: 80),
                                    SizedBox(height: 5),
                                    Text(
                                      'Click Here to Select Image',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Image.file(vM.file!, fit: BoxFit.cover),
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () async {
                    if (vM.file == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('please Select The image First'),
                        ),
                      );
                    }
                    final uploaded = await vM.uploadImage();
                    if (uploaded) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Image Uploaded Successfully')),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: !vM.isLoading
                      ? Text('Upload Image')
                      : CircularProgressIndicator(),
                ),
                SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    vM.removeImage();
                  },
                  child: Text('Remove Image'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showImageSourceDialog(
    BuildContext context,
    AddImageViewModel vm,
  ) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.photo_library, color: Colors.blue),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  vm.pickImageGallery();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.blue),
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  vm.pickImageCamera();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.cancel, color: Colors.grey),
                ),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
