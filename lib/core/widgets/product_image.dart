import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../../data/models/product.dart';
import 'figma_icon.dart';

/// Displays a product photo from [imageBase64], [Product.imageAsset], or a clean fallback icon.
class ProductImageBox extends StatelessWidget {
  final Product? product;
  final String? imageBase64;
  final String? imageAsset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final double iconSize;

  const ProductImageBox({
    super.key,
    this.product,
    this.imageBase64,
    this.imageAsset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedB64 = imageBase64 ?? product?.imageBase64;
    final resolvedAsset = imageAsset ?? product?.imageAsset;

    Widget child = _fallback(context);

    if (resolvedB64 != null && resolvedB64.isNotEmpty) {
      try {
        final bytes = base64Decode(resolvedB64);
        if (bytes.isNotEmpty) {
          child = Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => _assetOrFallback(context, resolvedAsset),
          );
        }
      } catch (_) {
        child = _assetOrFallback(context, resolvedAsset);
      }
    } else {
      child = _assetOrFallback(context, resolvedAsset);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }

  Widget _assetOrFallback(BuildContext context, String? asset) {
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: context.inputBg,
      alignment: Alignment.center,
      child: FigmaIcon(FigmaIcons.barang, size: iconSize, color: context.textMuted),
    );
  }
}
