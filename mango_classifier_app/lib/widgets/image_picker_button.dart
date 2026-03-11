// widgets/image_picker_button.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';

class ImagePickerButton extends StatelessWidget {
  final Function(ImageSource) onImageSelected;
  final bool isLoading;

  const ImagePickerButton({
    super.key,
    required this.onImageSelected,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          'Select Mango Image',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPickerButton(
              context,
              icon: Icons.camera_alt,
              label: "Camera",
              source: ImageSource.camera,
              color: isDark ? AppColors.primaryDark : AppColors.primary,
            ),
            const SizedBox(width: 20),
            _buildPickerButton(
              context,
              icon: Icons.photo_library,
              label: "Gallery",
              source: ImageSource.gallery,
              color:
                  isDark
                      ? AppColors.secondary.withOpacity(0.9)
                      : AppColors.secondary,
            ),
          ],
        ),
        if (isLoading) const SizedBox(height: 20),
        if (isLoading)
          LinearProgressIndicator(
            minHeight: 3,
            color: theme.colorScheme.primary,
            backgroundColor: Colors.transparent,
          ),
      ],
    );
  }

  Widget _buildPickerButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required ImageSource source,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          child: IconButton(
            icon: Icon(icon, size: 28, color: color),
            onPressed: isLoading ? null : () => onImageSelected(source),
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.all(15),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onBackground,
          ),
        ),
      ],
    );
  }
}
