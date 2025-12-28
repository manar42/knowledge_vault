import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  // Create an image
  final image = img.Image(width: 1024, height: 1024);

  // Fill background with Blue (Knowledge Vault Primary)
  // 0xFF3B82F6 -> R:59, G:130, B:246
  img.fill(image, color: img.ColorRgb8(59, 130, 246));

  // Draw a circle in Gold/Yellow
  // 0xFFFACC15 -> R:250, G:204, B:21
  img.fillCircle(image, x: 512, y: 512, radius: 400, color: img.ColorRgb8(250, 204, 21));

  // Draw Inner Circle (White)
  img.fillCircle(image, x: 512, y: 512, radius: 320, color: img.ColorRgb8(255, 255, 255));

  // Save to file
  final png = img.encodePng(image);
  File('assets/icon/app_icon.png').writeAsBytesSync(png);
  print('Icon generated successfully!');
}
