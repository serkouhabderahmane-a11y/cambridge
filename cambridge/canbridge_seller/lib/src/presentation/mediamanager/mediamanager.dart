import 'dart:io';
import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:flutter/material.dart';

class UploadFieldWidget extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;
  final List<String>? selectedImages;
  final double borderRadius;
  final Color borderColor;
  final Color backgroundColor;
  final TextStyle? hintTextStyle;
  final double verticalPadding;
  final double horizontalPadding;
  final double imageSize;

  const UploadFieldWidget({
    Key? key,
    required this.hintText,
    required this.onTap,
    this.selectedImages,
    this.borderRadius = 12,
    this.borderColor = const Color(0xFFBDBDBD),
    this.backgroundColor = Colors.white,
    this.hintTextStyle,
    this.verticalPadding = 20,
    this.horizontalPadding = 16,
    this.imageSize = 70,
  }) : super(key: key);

  static Future<String?> pickImage({
    required BuildContext context,
    bool fromCamera = false,
  }) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
    );
    return image?.path;
  }

  static void showImageSourceDialog({
    required BuildContext context,
    required Function(String imagePath) onImagePicked,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take Photo'),
                subtitle: const Text('Use camera to capture a new photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final path = await pickImage(context: context, fromCamera: true);
                  if (path != null) {
                    onImagePicked(path);
                  }
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select an existing photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final path = await pickImage(context: context, fromCamera: false);
                  if (path != null) {
                    onImagePicked(path);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = selectedImages ?? [];

    Widget buildImage(String path) {
      final isNetwork = path.startsWith('http');
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: isNetwork
            ? Image.network(
                path,
                width: 168,
                height: 108,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    width: 168,
                    height: 108,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 168,
                    height: 108,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, size: 40),
                  );
                },
              )
            : Image.file(
                File(path),
                width: 168,
                height: 108,
                fit: BoxFit.cover,
              ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: images.isEmpty
          ? Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.symmetric(
                  vertical: verticalPadding, horizontal: horizontalPadding),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(borderRadius),
                color: backgroundColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.add, color: Colors.grey.shade400, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    hintText,
                    style: hintTextStyle ??
                        TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                  ),
                ],
              ),
            )
          : SizedBox(
              height: 120,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: images.length + 1, // +1 for the "Add more" card
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (index < images.length) {
                    return buildImage(images[index]);
                  } else {
                    // Add more button
                    return GestureDetector(
                      onTap: onTap,
                      child: Container(
                        width: 168,
                        height: 108,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: Colors.grey.shade400),
                            const SizedBox(height: 4),
                            Text(
                              "Add more",
                              style: TextStyle(
                                  fontSize: 10, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
    );
  }
}

class MediaManagerPage extends StatefulWidget {
  final List<String> initialMedia;

  const MediaManagerPage({Key? key, required this.initialMedia})
      : super(key: key);

  @override
  _MediaManagerPageState createState() => _MediaManagerPageState();
}

class _MediaManagerPageState extends State<MediaManagerPage> {
  late List<String> media; // can be URL or local path
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    media = List<String>.from(widget.initialMedia);

    // If no initial media, prompt user to add an image
    if (media.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showImageSourceDialog());
    }
  }

  void showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take Photo'),
                subtitle: const Text('Use camera to capture a new photo'),
                onTap: () {
                  Navigator.pop(context);
                  addImage(fromCamera: true);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select an existing photo'),
                onTap: () {
                  Navigator.pop(context);
                  addImage(fromCamera: false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> addImage({required bool fromCamera}) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      setState(() {
        media.add(pickedFile.path);
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      media.removeAt(index);
    });
  }

  Widget _buildImage(String path) {
    final isNetwork = path.startsWith('http');
    print("ssssss" + isNetwork.toString());
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: isNetwork
          ? Image.network(
              path,
              fit: BoxFit.cover,
              width: double.infinity,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, size: 40),
                );
              },
            )
          : Image.file(
              File(path),
              fit: BoxFit.cover,
              width: double.infinity,
            ),
    );
  }

  /// Convert URL to local File
  Future<File?> _urlToFile(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final tempDir = await getTemporaryDirectory();
        final file = File(
            '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
        await file.writeAsBytes(bytes);
        return file;
      } else {
        debugPrint(
            "Failed to download image: $imageUrl -> Status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("Failed to download image: $imageUrl -> $e");
      return null;
    }
  }

  /// Get all media as local files (convert URLs to Files)
  Future<List<File>> getMediaFiles() async {
    List<File> files = [];
    for (String path in media) {
      if (path.startsWith('http')) {
        final file = await _urlToFile(path);
        if (file != null) files.add(file);
      } else {
        final localFile = File(path);
        if (await localFile.exists()) {
          files.add(localFile);
        } else {
          debugPrint("Local file not found: $path");
        }
      }
    }
    return files;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Upload Photos"),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: showImageSourceDialog,
            icon: const Icon(Icons.add, color: Colors.black),
          ),
        ],
      ),
      body: SafeArea(
        child: media.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.photo, size: 80, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      "No photos yet",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: media.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      _buildImage(media[index]),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () => removeImage(index),
                          child: const CircleAvatar(
                            backgroundColor: Colors.black54,
                            radius: 16,
                            child: Icon(Icons.delete,
                                size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () async {
              final files = await getMediaFiles(); // all URLs -> Files
              Navigator.pop(context, files);
            },
            style: ElevatedButton.styleFrom(
              shape: const StadiumBorder(),
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: Colors.blue,
            ),
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
