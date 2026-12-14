import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class ArtworkService {
  final Directory folder;
  final http.Client client;

  ArtworkService(this.folder, this.client);

  File _file(String url) {
    //use the same filename even if the app folder moves on ios
    final name = sha256.convert(utf8.encode(url));
    return File('${folder.path}/$name.cover');
  }

  Future<bool> _valid(Uint8List bytes) async {
    try {
      final image = await ui.instantiateImageCodec(bytes, targetWidth: 1);
      try {
        final frame = await image.getNextFrame();
        frame.image.dispose();
        return true;
      } finally {
        image.dispose();
      }
    } catch (_) {
      return false;
    }
  }

  Future<File?> load(String url) async {
    final file = _file(url);
    try {
      if (await file.exists()) {
        if (await _valid(await file.readAsBytes())) return file;
        await file.delete();
      }
      final response = await client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200 || !await _valid(response.bodyBytes)) {
        return null;
      }
      await folder.create(recursive: true);
      //only expose the finished file to the album screen
      final temp = File('${file.path}.part');
      await temp.writeAsBytes(response.bodyBytes);
      return await temp.rename(file.path);
    } catch (_) {
      //saving an album should still work offline
      return null;
    }
  }

  Future<void> remove(String url) async {
    try {
      final file = _file(url);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      //the album was already removed from storage
    }
  }
}
