import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';

class ProfileAvatar extends StatefulWidget {
  final Uint8List? initialImage;
  final ValueChanged<Uint8List>? onImageSelected;

  const ProfileAvatar({super.key, this.initialImage, this.onImageSelected});

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  Uint8List? _profileImage;

  @override
  void initState() {
    super.initState();
    _profileImage = widget.initialImage;
  }

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialImage != widget.initialImage) {
      _profileImage = widget.initialImage;
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _profileImage = bytes;
      });

      widget.onImageSelected?.call(bytes);
    } catch (e) {
      debugPrint('Profile image selection failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final radius = AppDimensions.profileAvatarRadius(width);
    final cameraSize = AppDimensions.profileCameraButtonSize(width);
    final cameraIconSize = AppDimensions.profileCameraIconSize(width);

    return SizedBox(
      width: radius * 2 + 8,
      height: radius * 2 + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Profile image and outer mint border
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFB8EBDD), width: 2.5),
            ),
            child: CircleAvatar(
              radius: radius,
              backgroundColor: AppColors.splashColor,
              backgroundImage: _profileImage != null
                  ? MemoryImage(_profileImage!)
                  : null,
              child: _profileImage == null
                  ? Icon(
                      Icons.person,
                      size: radius,
                      color: AppColors.secondaryColor,
                    )
                  : null,
            ),
          ),

          // Camera button overlapping bottom-right edge
          Positioned(
            right: 0,
            bottom: 0,
            child: Material(
              color: AppColors.secondaryColor,
              shape: CircleBorder(
                side: BorderSide(color: AppColors.surfaceColor, width: 2),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _pickProfileImage,
                child: SizedBox(
                  width: cameraSize,
                  height: cameraSize,
                  child: Icon(
                    Icons.camera_alt,
                    size: cameraIconSize,
                    color: AppColors.surfaceColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
