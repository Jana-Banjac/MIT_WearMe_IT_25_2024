import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PickImageWidget extends StatefulWidget {
  const PickImageWidget({
    super.key,
    this.pickedImage,
    this.imageUrl,
    this.isLoading = false,
    required this.onEdit,
  });

  final XFile? pickedImage;
  final String? imageUrl;
  final bool isLoading;
  final VoidCallback onEdit;

  @override
  State<PickImageWidget> createState() => _PickImageWidgetState();
}

class _PickImageWidgetState extends State<PickImageWidget> {
  Future<Uint8List>? _pickedImageBytes;

  @override
  void initState() {
    super.initState();
    _loadPickedImage();
  }

  @override
  void didUpdateWidget(covariant PickImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pickedImage != oldWidget.pickedImage) {
      _loadPickedImage();
    }
  }

  void _loadPickedImage() {
    _pickedImageBytes = widget.pickedImage?.readAsBytes();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.imageUrl;
    final hasNetworkImage = imageUrl != null && imageUrl.isNotEmpty;

    return Center(
      child: Stack(
        children: [
          FutureBuilder<Uint8List>(
            future: _pickedImageBytes,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return CircleAvatar(
                  radius: 48,
                  backgroundImage: MemoryImage(snapshot.data!),
                );
              }
              if (widget.pickedImage == null && hasNetworkImage) {
                return CircleAvatar(
                  radius: 48,
                  child: ClipOval(
                    child: Image.network(
                      imageUrl!,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.person_outline, size: 48),
                    ),
                  ),
                );
              }
              return const CircleAvatar(
                radius: 48,
                child: Icon(Icons.person_outline, size: 48),
              );
            },
          ),
          if (widget.isLoading)
            const Positioned.fill(
              child: CircleAvatar(
                radius: 48,
                child: CircularProgressIndicator(),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: IconButton.filled(
              onPressed: widget.isLoading ? null : widget.onEdit,
              tooltip: 'Change profile photo',
              icon: const Icon(Icons.edit),
            ),
          ),
        ],
      ),
    );
  }
}
