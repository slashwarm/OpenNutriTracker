import 'package:flutter/widgets.dart';

import 'meal_image_utils_native.dart'
    if (dart.library.js_interop) 'meal_image_utils_web.dart';

Widget getPlatformFileImage({
  required String path,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  WidgetBuilder? errorBuilder,
}) {
  return getPlatformFileImageImpl(
    path: path,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: errorBuilder,
  );
}
