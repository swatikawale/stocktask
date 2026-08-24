import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart';

void main() {
  var src = File('assets/images/app_logo.png');
  if (!src.existsSync()) {
    src = File('assets/logo_new.png');
  }
  if (!src.existsSync()) {
    print(
      'Source icon not found in assets/images/app_logo.png or assets/logo_new.png',
    );
    exit(1);
  }
  final srcImg = decodeImage(src.readAsBytesSync())!;

  final mipmaps = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };

  for (final entry in mipmaps.entries) {
    final dir = Directory('android/app/src/main/res/${entry.key}');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final target = copyResize(
      srcImg,
      width: entry.value,
      height: entry.value,
      interpolation: Interpolation.cubic,
    );
    final out = File('${dir.path}/ic_launcher.png');
    out.writeAsBytesSync(encodePng(target));
    print('Wrote ${out.path}');
  }

  final appIconDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
  final contentsFile = File('${appIconDir.path}/Contents.json');
  if (!contentsFile.existsSync()) {
    print('iOS AppIcon Contents.json not found, skipping iOS icons.');
    return;
  }
  final contents = jsonDecode(contentsFile.readAsStringSync());
  final images = contents['images'] as List<dynamic>;
  for (final imgEntry in images) {
    final size = imgEntry['size'] as String;
    final scale = imgEntry['scale'] as String;
    final filename = imgEntry['filename'] as String;
    final dims = size.split('x').map((s) => double.parse(s)).toList();
    final base = dims[0];
    final scaleNum = int.parse(scale.replaceAll('x', ''));
    final px = (base * scaleNum).toInt();
    final resized = copyResize(
      srcImg,
      width: px,
      height: px,
      interpolation: Interpolation.cubic,
    );
    final outFile = File('${appIconDir.path}/$filename');
    outFile.writeAsBytesSync(encodePng(resized));
    print('Wrote ${outFile.path} (${px}x$px)');
  }
}
