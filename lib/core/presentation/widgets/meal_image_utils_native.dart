import 'dart:io';
import 'package:flutter/widgets.dart';

Widget getPlatformFileImageImpl({
  required String path,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  WidgetBuilder? errorBuilder,
}) {
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: errorBuilder != null
        ? (context, error, stackTrace) => errorBuilder(context)
        : null,
  );
}
