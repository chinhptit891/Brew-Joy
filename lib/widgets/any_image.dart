import 'dart:io';

import 'package:flutter/material.dart';

import 'smart_asset.dart';

/// Renders an image from any source this app produces:
///  - bundled asset (`assets/...`) or SVG -> via [SmartAsset]
///  - network URL (`http(s)://...`)   -> [Image.network]
///  - device file path                -> [Image.file] (picked photos)
class AnyImage extends StatelessWidget {
  const AnyImage(
    this.src, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.semanticLabel,
  });

  final String src;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final String? semanticLabel;

  bool get _isSvg => src.toLowerCase().endsWith('.svg');
  bool get _isNetwork => src.startsWith('http://') || src.startsWith('https://');
  bool get _isAsset => src.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    if (_isSvg || _isAsset) {
      return SmartAsset(
        src,
        width: width,
        height: height,
        fit: fit,
        color: color,
        semanticLabel: semanticLabel,
      );
    }
    if (_isNetwork) {
      return Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        color: color,
        colorBlendMode: color == null ? null : BlendMode.srcIn,
        semanticLabel: semanticLabel,
        loadingBuilder: (c, child, p) =>
            p == null ? child : const _ImageSpinner(),
        errorBuilder: (c, e, s) => const _ImageBroken(),
      );
    }
    // device file path (picked photo)
    return Image.file(
      File(src),
      width: width,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      semanticLabel: semanticLabel,
      errorBuilder: (c, e, s) => const _ImageBroken(),
    );
  }
}

class _ImageSpinner extends StatelessWidget {
  const _ImageSpinner();
  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      );
}

class _ImageBroken extends StatelessWidget {
  const _ImageBroken();
  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(Icons.broken_image_outlined),
      );
}
