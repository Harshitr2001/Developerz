import 'package:developerz/services/api_client.dart';
import 'package:developerz/theme.dart';
import 'package:developerz/utils/actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

/// A developer's picture, or their initial when there is none.
class Avatar extends StatelessWidget {
  final String name;
  final String image;
  final double size;

  const Avatar({super.key, required this.name, required this.image, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final initial = ColoredBox(
      color: AppColors.tealSoft,
      child: Center(
        child: Text(
          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * 0.42,
            fontWeight: FontWeight.w600,
            color: AppColors.tealInk,
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: image.isEmpty ? initial : _RemoteImage(image: image, fallback: initial),
        ),
      ),
    );
  }
}

/// A project's wide picture, or a plain code icon when there is none.
class ProjectPicture extends StatelessWidget {
  final String image;

  const ProjectPicture({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.tealSoft,
      child: Center(child: Icon(Icons.code, size: 48, color: AppColors.teal)),
    );
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: image.isEmpty ? placeholder : _RemoteImage(image: image, fallback: placeholder),
    );
  }
}

class _RemoteImage extends StatelessWidget {
  final String image;
  final Widget fallback;

  const _RemoteImage({required this.image, required this.fallback});

  @override
  Widget build(BuildContext context) => Image.network(
    context.read<ApiClient>().fileUrl(image),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => fallback,
    frameBuilder: (_, child, frame, isInMemory) =>
        frame == null && !isInMemory ? const ColoredBox(color: AppColors.border) : child,
  );
}

/// Shows [current], or the newly picked picture, with a button to choose another.
class PictureField extends StatelessWidget {
  final Uint8List? picked;
  final ValueChanged<Uint8List> onPicked;
  final Widget current;
  final String label;

  /// Width and height of the preview.
  final Size size;
  final double radius;

  const PictureField({
    super.key,
    required this.picked,
    required this.onPicked,
    required this.current,
    required this.label,
    required this.size,
    required this.radius,
  });

  Future<void> _pick(BuildContext context) async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file != null) onPicked(await file.readAsBytes());
    } on PlatformException {
      if (context.mounted) context.showMessage('The picture could not be opened');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = picked;
    return Column(
      spacing: 8,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox.fromSize(
            size: size,
            child: bytes == null
                ? current
                : Image.memory(bytes, fit: BoxFit.cover, semanticLabel: 'Chosen picture'),
          ),
        ),
        TextButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(label),
        ),
      ],
    );
  }
}
