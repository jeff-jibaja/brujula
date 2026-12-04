import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';

import '../datasources/drive_datasource.dart';
import '../datasources/google_auth_datasource.dart';
import '../datasources/local_cache_datasource.dart';
import '../mappers/finanzas_excel_mapper.dart';
import '../models/finanzas_data.dart';

class ResultadoCarga {
  const ResultadoCarga({
    required this.data,
    required this.desdeCache,
    this.actualizado,
    this.error,
  });

  final FinanzasData data;
  final bool desdeCache;
  final DateTime? actualizado;

  /// Por qué no se pudo leer Drive (cuando [desdeCache] es true).
  final Object? error;
}

/// Única puerta de entrada a los datos. El Excel de Drive es la fuente de verdad.
class FinanzasRepository {
  FinanzasRepository({
    required GoogleAuthDataSource auth,
    required DriveDataSource drive,
    required LocalCacheDataSource cache,
  })  : _auth = auth,
        _drive = drive,
        _cache = cache;

  final GoogleAuthDataSource _auth;
  final DriveDataSource _drive;
  final LocalCacheDataSource _cache;

  /// Descarga el Excel. Si Drive falla, devuelve la copia local (si hay).
  Future<ResultadoCarga> cargar({bool interactivo = false}) async {
    try {
      final api = await _auth.driveApi(interactivo: interactivo);
      final bytes = await _drive.descargar(api);
      debugPrint('[Finanzas] Excel descargado: ${bytes.length} bytes');
      await _cache.guardar(bytes);
      final FinanzasData data;
      try {
        data = FinanzasExcelMapper.leer(bytes);
      } catch (e, st) {
        debugPrint('[Finanzas] Error al parsear el Excel: $e');
        debugPrint(st.toString());
        rethrow;
      }
      return ResultadoCarga(
        data: data,
        desdeCache: false,
        actualizado: DateTime.now(),
      );
    } on PermisoDriveRequerido {
      rethrow;
    } catch (e, st) {
      debugPrint('[Finanzas] Error al cargar desde Drive: $e');
      debugPrint(st.toString());
      final copia = await _cache.leer();
      if (copia == null) rethrow;
      return ResultadoCarga(
        data: FinanzasExcelMapper.leer(copia),
        desdeCache: true,
        actualizado: await _cache.fechaGuardado(),
        error: e,
      );
    }
  }

  Future<FinanzasData> agregarGasto(Gasto g) =>
      _modificar((x) => FinanzasExcelMapper.agregarGasto(x, g));

  Future<FinanzasData> eliminarGasto(String id) => _modificar((x) {
        FinanzasExcelMapper.eliminarPorId(x, FinanzasExcelMapper.hojaGastos, id);
      });

  Future<FinanzasData> agregarPago(Pago p) =>
      _modificar((x) => FinanzasExcelMapper.agregarPago(x, p));

  Future<FinanzasData> eliminarPago(String id) => _modificar((x) {
        FinanzasExcelMapper.eliminarPorId(x, FinanzasExcelMapper.hojaPagos, id);
      });

  Future<FinanzasData> marcarAccion(String accion, bool hecho) =>
      _modificar((x) => FinanzasExcelMapper.marcarAccion(x, accion, hecho));

  Future<FinanzasData> actualizarDeuda(
          Deuda nuevaVersion, HistorialDeudaEntry entrada) =>
      _modificar((x) {
        FinanzasExcelMapper.actualizarDeuda(x, nuevaVersion);
        FinanzasExcelMapper.agregarHistorialDeuda(x, entrada);
      });

  /// Los cambios se aplican uno detrás de otro, para que dos toques seguidos
  /// no descarguen y suban el archivo al mismo tiempo.
  Future<void> _cola = Future<void>.value();

  Future<FinanzasData> _modificar(void Function(Excel excel) cambio) {
    final resultado = _cola.then((_) => _modificarAhora(cambio));
    _cola = resultado.then<void>((_) {}, onError: (Object _) {});
    return resultado;
  }

  /// Siempre parte de la versión más reciente en Drive, así no pisas
  /// cambios que hayas hecho en el Excel desde la computadora.
  Future<FinanzasData> _modificarAhora(void Function(Excel excel) cambio) async {
    final api = await _auth.driveApi();
    final bytes = await _drive.descargar(api);
    final excel = Excel.decodeBytes(bytes);
    cambio(excel);
    final nuevos = excel.save();
    if (nuevos == null) {
      throw StateError('No se pudo generar el archivo Excel.');
    }
    await _drive.subir(api, nuevos);
    await _cache.guardar(nuevos);
    return FinanzasExcelMapper.leer(nuevos);
  }

  Future<void> limpiar() async {
    _drive.olvidarArchivo();
    await _cache.borrar();
  }
}
