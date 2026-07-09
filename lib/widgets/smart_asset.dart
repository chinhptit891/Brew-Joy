import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Loads an asset with the correct decoder based on its file type.
///
/// This is the fix for the "PNG loaded as SVG" bug: the previous code called
/// [Image.asset] on files named `.svg` that were actually PNGs (and vice
/// versa). [SmartAsset] routes `.svg` files through [SvgPicture] and every
/// other extension through [Image.asset], so a PNG is never handed to the SVG
/// parser again.
class SmartAsset extends StatelessWidget {
  const SmartAsset(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.color,
    this.semanticLabel,
  });

  final String asset;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color; // tint (SVG uses srcIn; raster uses srcIn blend)
  final String? semanticLabel;

  bool get _isSvg => asset.toLowerCase().endsWith('.svg');

  @override
  Widget build(BuildContext context) {
    final fit = this.fit ?? BoxFit.cover;
    if (_isSvg) {
      return SvgPicture.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        colorFilter:
            color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
      );
    }
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
    );
  }
}
