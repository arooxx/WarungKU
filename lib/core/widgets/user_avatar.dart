import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

export 'warung_widgets.dart';

/// Displays user's uploaded profile photo (base64) or fallback initials inside a CircleAvatar.
class UserAvatar extends StatelessWidget {
  final String name;
  final String? avatarBase64;
  final double radius;
  final Color? backgroundColor;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.avatarBase64,
    this.radius = 20,
    this.backgroundColor,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    Uint8List? bytes;
    if (avatarBase64 != null && avatarBase64!.isNotEmpty) {
      try {
        bytes = base64Decode(avatarBase64!);
      } catch (_) {
        bytes = null;
      }
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? AppColors.navy,
      backgroundImage: bytes != null ? MemoryImage(bytes) : null,
      child: bytes == null
          ? Text(
              Formatters.initials(name),
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }
}
