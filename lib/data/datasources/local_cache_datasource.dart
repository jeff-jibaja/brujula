import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Copia local del Excel para ver tus datos sin conexión.
class LocalCacheDataSource {
  static const _nombre = 'finanzas_cache.xlsx';

  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_nombre');
  }

  Future<void> guardar(List<int> bytes) async {
    final f = await _archivo();
    await f.writeAsBytes(bytes, flush: true);
  }

  Future<Uint8List?> leer() async {
    final f = await _archivo();
    if (!await f.exists()) return null;
    return f.readAsBytes();
  }

  Future<DateTime?> fechaGuardado() async {
    final f = await _archivo();
    if (!await f.exists()) return null;
    return f.lastModified();
  }

  Future<void> borrar() async {
    final f = await _archivo();
    if (await f.exists()) await f.delete();
  }
}
