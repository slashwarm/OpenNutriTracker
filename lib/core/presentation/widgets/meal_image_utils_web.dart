import 'package:flutter/widgets.dart';

Widget getPlatformFileImageImpl({
  required String path,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  WidgetBuilder? errorBuilder,
}) {
  // On web, local paths are usually blob URLs or assets.
  // If it's a blob url or network url, Image.network works.
  return Image.network(
    path,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: errorBuilder != null
        ? (context, error, stackTrace) => errorBuilder(context)
        : null,
  );
}
