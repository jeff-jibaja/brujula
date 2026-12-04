import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:googleapis/drive/v3.dart' as drive;

import '../../core/config/app_config.dart';

/// Descarga y sube el Excel en Google Drive.
class DriveDataSource {
  String? _idArchivo;

  /// Busca el Excel en tu Drive; si no existe, sube la plantilla.
  Future<String> asegurarArchivo(drive.DriveApi api) async {
    final existente = _idArchivo;
    if (existente != null) return existente;

    final resultado = await api.files.list(
      q: "name = '${AppConfig.nombreArchivo}' and trashed = false",
      spaces: 'drive',
      orderBy: 'modifiedTime desc',
      $fields: 'files(id, name, modifiedTime)',
    );
    final archivos = resultado.files ?? const <drive.File>[];
    if (archivos.isNotEmpty && archivos.first.id != null) {
      return _idArchivo = archivos.first.id!;
    }

    final plantilla = await rootBundle.load(AppConfig.plantillaAsset);
    final bytes = plantilla.buffer.asUint8List();
    final creado = await api.files.create(
      drive.File()
        ..name = AppConfig.nombreArchivo
        ..mimeType = AppConfig.xlsxMime,
      uploadMedia: _media(bytes),
      $fields: 'id',
    );
    return _idArchivo = creado.id!;
  }

  Future<Uint8List> descargar(drive.DriveApi api) async {
    final id = await asegurarArchivo(api);
    final media = await api.files.get(
      id,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    final buffer = BytesBuilder(copy: false);
    await for (final parte in media.stream) {
      buffer.add(parte);
    }
    return buffer.takeBytes();
  }

  Future<void> subir(drive.DriveApi api, List<int> bytes) async {
    final id = await asegurarArchivo(api);
    await api.files.update(drive.File(), id, uploadMedia: _media(bytes));
  }

  void olvidarArchivo() => _idArchivo = null;

  drive.Media _media(List<int> bytes) => drive.Media(
        Stream<List<int>>.value(bytes),
        bytes.length,
        contentType: AppConfig.xlsxMime,
      );
}
