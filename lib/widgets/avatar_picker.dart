import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../supabase_service.dart';

class AvatarPicker extends StatefulWidget {
  final String userId;
  final String? currentAvatarUrl;
  final Function(String) onAvatarUpdated;

  const AvatarPicker({
    super.key,
    required this.userId,
    this.currentAvatarUrl,
    required this.onAvatarUpdated,
  });

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  String? _avatarUrl;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _avatarUrl = widget.currentAvatarUrl;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _pickAndUploadAvatar,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey[200],
            backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                ? NetworkImage(_avatarUrl!)
                : null,
            child: _avatarUrl == null || _avatarUrl!.isEmpty
                ? Icon(Icons.person, size: 40, color: Colors.grey[400])
                : null,
          ),
          if (_isLoading)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.5),
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.blue[700],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );

      if (image == null) return;

      setState(() => _isLoading = true);

      final fileName = 'avatar_${widget.userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = fileName;

      String? imageUrl;

      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        final supabaseService = SupabaseService();
        imageUrl = await supabaseService.uploadImageWeb(
          bucket: 'avatars',
          path: filePath,
          bytes: bytes,
        );
      } else {
        final file = File(image.path);
        final supabaseService = SupabaseService();
        imageUrl = await supabaseService.uploadImage(
          bucket: 'avatars',
          path: filePath,
          file: file,
        );
      }

      if (imageUrl != null) {
        final supabaseService = SupabaseService();
        final success = await supabaseService.updateUserAvatar(
          widget.userId,
          imageUrl,
        );

        if (success) {
          setState(() {
            _avatarUrl = imageUrl;
          });
          widget.onAvatarUpdated(imageUrl);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Аватар обновлён!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Ошибка загрузки аватара: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка загрузки аватара'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}