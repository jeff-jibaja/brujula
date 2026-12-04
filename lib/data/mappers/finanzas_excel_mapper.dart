import 'package:excel/excel.dart';

import '../../core/utils/formatters.dart';
import '../models/finanzas_data.dart';

/// Convierte el Excel en modelos y aplica cambios sobre él.
///
/// Las columnas se buscan por el nombre del encabezado (fila 1), así que
/// puedes reordenarlas en el Excel sin romper la app. No cambies los nombres.
class FinanzasExcelMapper {
  FinanzasExcelMapper._();

  static const hojaFlujo = 'Flujo';
  static const hojaDeudas = 'Deudas';
  static const hojaPlan = 'Plan';
  static const hojaGastos = 'Gastos';
  static const hojaPresupuesto = 'Presupuesto';
  static const hojaPagos = 'Pagos';
  static const hojaHistorialDeudas = 'HistorialDeudas';

  static const encabezadosGastos = [
    'Id',
    'Fecha',
    'Categoria',
    'Descripcion',
    'Monto',
    'Metodo',
  ];
  static const encabezadosPagos = ['Id', 'Fecha', 'Deuda', 'Monto', 'Nota'];
  static const encabezadosHistorialDeudas = [
    'Id',
    'Fecha',
    'Deuda',
    'Saldo',
    'TEA',
    'Cuota',
    'CuotasRestantes',
    'Nota',
  ];

  // =================== Lectura ===================

  static FinanzasData leer(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    return FinanzasData(
      flujo: _filas(excel, hojaFlujo)
          .map((r) => FlujoItem(
                concepto: r.texto('Concepto'),
                categoria: r.texto('Categoria'),
                actual: r.numero('Actual') ?? 0,
                reestructurado: r.numero('Reestructurado') ?? 0,
                venderLote: r.numero('VenderLote') ?? 0,
                nota: r.texto('Nota'),
              ))
          .where((f) => f.concepto.isNotEmpty)
          .toList(),
      deudas: _filas(excel, hojaDeudas)
          .map((r) => Deuda(
                nombre: r.texto('Deuda'),
                tipo: r.texto('Tipo'),
                saldo: r.numero('Saldo'),
                tea: r.numero('TEA'),
                cuota: r.numero('Cuota'),
                cuotasRestantes: r.numero('CuotasRestantes')?.round(),
                prioridad: r.numero('Prioridad')?.round(),
                nota: r.texto('Nota'),
              ))
          .where((d) => d.nombre.isNotEmpty)
          .toList(),
      plan: _filas(excel, hojaPlan)
          .map((r) => PlanItem(
                accion: r.texto('Accion'),
                hecho: _esSi(r.texto('Hecho')),
                cuando: r.texto('Cuando'),
                impacto: r.texto('Impacto'),
              ))
          .where((p) => p.accion.isNotEmpty)
          .toList(),
      gastos: _filas(excel, hojaGastos)
          .map((r) {
            final fecha = r.fecha('Fecha');
            final monto = r.numero('Monto');
            if (fecha == null || monto == null) return null;
            return Gasto(
              id: r.texto('Id').isEmpty ? 'fila-${r.indice}' : r.texto('Id'),
              fecha: fecha,
              categoria:
                  r.texto('Categoria').isEmpty ? 'Otros' : r.texto('Categoria'),
              descripcion: r.texto('Descripcion'),
              monto: monto,
              metodo: r.texto('Metodo').isEmpty ? 'Débito' : r.texto('Metodo'),
            );
          })
          .whereType<Gasto>()
          .toList(),
      presupuesto: _filas(excel, hojaPresupuesto)
          .map((r) => PresupuestoItem(
                categoria: r.texto('Categoria'),
                monto: r.numero('Monto') ?? 0,
              ))
          .where((p) => p.categoria.isNotEmpty)
          .toList(),
      pagos: _filas(excel, hojaPagos)
          .map((r) {
            final fecha = r.fecha('Fecha');
            final monto = r.numero('Monto');
            if (fecha == null || monto == null) return null;
            return Pago(
              id: r.texto('Id').isEmpty ? 'fila-${r.indice}' : r.texto('Id'),
              fecha: fecha,
              deuda: r.texto('Deuda'),
              monto: monto,
              nota: r.texto('Nota'),
            );
          })
          .whereType<Pago>()
          .toList(),
      historial: _filas(excel, hojaHistorialDeudas)
          .map((r) {
            final fecha = r.fecha('Fecha');
            final saldo = r.numero('Saldo');
            if (fecha == null || saldo == null || r.texto('Deuda').isEmpty) {
              return null;
            }
            return HistorialDeudaEntry(
              id: r.texto('Id').isEmpty ? 'fila-${r.indice}' : r.texto('Id'),
              fecha: fecha,
              deuda: r.texto('Deuda'),
              saldo: saldo,
              tea: r.numero('TEA'),
              cuota: r.numero('Cuota'),
              cuotasRestantes: r.numero('CuotasRestantes')?.round(),
              nota: r.texto('Nota'),
            );
          })
          .whereType<HistorialDeudaEntry>()
          .toList(),
    );
  }

  // =================== Escritura ===================

  static void agregarGasto(Excel excel, Gasto g) {
    final hoja = _hojaConEncabezados(excel, hojaGastos, encabezadosGastos);
    final col = _indiceEncabezados(hoja);
    final fila = List<CellValue?>.filled(col.length, null);
    void poner(String nombre, CellValue valor) {
      final i = col[nombre];
      if (i != null) fila[i] = valor;
    }

    poner('Id', TextCellValue(g.id));
    poner('Fecha', TextCellValue(Fmt.fechaIso(g.fecha)));
    poner('Categoria', TextCellValue(g.categoria));
    poner('Descripcion', TextCellValue(g.descripcion));
    poner('Monto', DoubleCellValue(g.monto));
    poner('Metodo', TextCellValue(g.metodo));
    hoja.appendRow(fila);
  }

  static void agregarPago(Excel excel, Pago p) {
    final hoja = _hojaConEncabezados(excel, hojaPagos, encabezadosPagos);
    final col = _indiceEncabezados(hoja);
    final fila = List<CellValue?>.filled(col.length, null);
    void poner(String nombre, CellValue valor) {
      final i = col[nombre];
      if (i != null) fila[i] = valor;
    }

    poner('Id', TextCellValue(p.id));
    poner('Fecha', TextCellValue(Fmt.fechaIso(p.fecha)));
    poner('Deuda', TextCellValue(p.deuda));
    poner('Monto', DoubleCellValue(p.monto));
    poner('Nota', TextCellValue(p.nota));
    hoja.appendRow(fila);
  }

  /// Agrega un punto al historial de una deuda. Si ya hay uno del mismo mes
  /// para esa deuda, lo reemplaza (no duplica si subes el mismo estado de
  /// cuenta más de una vez).
  static void agregarHistorialDeuda(Excel excel, HistorialDeudaEntry h) {
    final hoja =
        _hojaConEncabezados(excel, hojaHistorialDeudas, encabezadosHistorialDeudas);
    final cols = _indiceEncabezados(hoja);
    final colDeuda = cols['Deuda'];
    final colFecha = cols['Fecha'];

    void celda(int fila, String nombreCol, CellValue valor) {
      final i = cols[nombreCol];
      if (i == null) return;
      hoja.updateCell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: fila), valor);
    }

    if (colDeuda != null && colFecha != null) {
      final filas = hoja.rows;
      for (var i = 1; i < filas.length; i++) {
        final fila = filas[i];
        final nombre = colDeuda < fila.length ? _texto(fila[colDeuda]?.value) : '';
        final fecha =
            colFecha < fila.length ? _fecha(fila[colFecha]?.value) : null;
        final mismoMes = fecha != null &&
            fecha.year == h.fecha.year &&
            fecha.month == h.fecha.month;
        if (nombre == h.deuda && mismoMes) {
          celda(i, 'Id', TextCellValue(h.id));
          celda(i, 'Fecha', TextCellValue(Fmt.fechaIso(h.fecha)));
          celda(i, 'Saldo', DoubleCellValue(h.saldo));
          if (h.tea != null) celda(i, 'TEA', DoubleCellValue(h.tea!));
          if (h.cuota != null) celda(i, 'Cuota', DoubleCellValue(h.cuota!));
          if (h.cuotasRestantes != null) {
            celda(i, 'CuotasRestantes', IntCellValue(h.cuotasRestantes!));
          }
          celda(i, 'Nota', TextCellValue(h.nota));
          return;
        }
      }
    }

    // No había un punto de ese mes: se agrega como fila nueva.
    final fila = List<CellValue?>.filled(cols.length, null);
    void poner(String nombre, CellValue valor) {
      final i = cols[nombre];
      if (i != null) fila[i] = valor;
    }

    poner('Id', TextCellValue(h.id));
    poner('Fecha', TextCellValue(Fmt.fechaIso(h.fecha)));
    poner('Deuda', TextCellValue(h.deuda));
    poner('Saldo', DoubleCellValue(h.saldo));
    if (h.tea != null) poner('TEA', DoubleCellValue(h.tea!));
    if (h.cuota != null) poner('Cuota', DoubleCellValue(h.cuota!));
    if (h.cuotasRestantes != null) {
      poner('CuotasRestantes', IntCellValue(h.cuotasRestantes!));
    }
    poner('Nota', TextCellValue(h.nota));
    hoja.appendRow(fila);
  }

  /// Actualiza la fila de "Deudas" con ese nombre (o la crea si no existe).
  static void actualizarDeuda(Excel excel, Deuda d) {
    final hoja = _hojaConEncabezados(excel, hojaDeudas, [
      'Deuda',
      'Tipo',
      'Saldo',
      'TEA',
      'Cuota',
      'CuotasRestantes',
      'Prioridad',
      'Nota',
    ]);
    final cols = _indiceEncabezados(hoja);
    final colNombre = cols['Deuda'];
    if (colNombre == null) return;

    void celda(int fila, String nombreCol, CellValue valor) {
      final i = cols[nombreCol];
      if (i == null) return;
      hoja.updateCell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: fila), valor);
    }

    final filas = hoja.rows;
    for (var i = 1; i < filas.length; i++) {
      final fila = filas[i];
      final nombre = colNombre < fila.length ? _texto(fila[colNombre]?.value) : '';
      if (nombre == d.nombre) {
        celda(i, 'Tipo', TextCellValue(d.tipo));
        if (d.saldo != null) celda(i, 'Saldo', DoubleCellValue(d.saldo!));
        if (d.tea != null) celda(i, 'TEA', DoubleCellValue(d.tea!));
        if (d.cuota != null) celda(i, 'Cuota', DoubleCellValue(d.cuota!));
        if (d.cuotasRestantes != null) {
          celda(i, 'CuotasRestantes', IntCellValue(d.cuotasRestantes!));
        }
        return;
      }
    }

    // No existía: se agrega como fila nueva.
    final nueva = List<CellValue?>.filled(cols.length, null);
    void poner(String nombreCol, CellValue valor) {
      final i = cols[nombreCol];
      if (i != null) nueva[i] = valor;
    }

    poner('Deuda', TextCellValue(d.nombre));
    poner('Tipo', TextCellValue(d.tipo));
    if (d.saldo != null) poner('Saldo', DoubleCellValue(d.saldo!));
    if (d.tea != null) poner('TEA', DoubleCellValue(d.tea!));
    if (d.cuota != null) poner('Cuota', DoubleCellValue(d.cuota!));
    if (d.cuotasRestantes != null) {
      poner('CuotasRestantes', IntCellValue(d.cuotasRestantes!));
    }
    hoja.appendRow(nueva);
  }

  /// Borra la fila cuyo `Id` coincide. Devuelve false si no la encontró.
  static bool eliminarPorId(Excel excel, String nombreHoja, String id) {
    final hoja = excel.tables[nombreHoja];
    if (hoja == null) return false;
    final col = _indiceEncabezados(hoja)['Id'];
    if (col == null) return false;

    final filas = hoja.rows;
    for (var i = 1; i < filas.length; i++) {
      final fila = filas[i];
      final valor = col < fila.length ? _texto(fila[col]?.value) : '';
      // Filas sin Id (escritas a mano) se identifican como "fila-N".
      if (valor == id || (valor.isEmpty && id == 'fila-$i')) {
        hoja.removeRow(i);
        return true;
      }
    }
    return false;
  }

  static bool marcarAccion(Excel excel, String accion, bool hecho) {
    final hoja = excel.tables[hojaPlan];
    if (hoja == null) return false;
    final cols = _indiceEncabezados(hoja);
    final colAccion = cols['Accion'];
    final colHecho = cols['Hecho'];
    if (colAccion == null || colHecho == null) return false;

    final filas = hoja.rows;
    for (var i = 1; i < filas.length; i++) {
      final fila = filas[i];
      final texto = colAccion < fila.length ? _texto(fila[colAccion]?.value) : '';
      if (texto == accion) {
        hoja.updateCell(
          CellIndex.indexByColumnRow(columnIndex: colHecho, rowIndex: i),
          TextCellValue(hecho ? 'SI' : 'NO'),
        );
        return true;
      }
    }
    return false;
  }

  // =================== Ayudantes ===================

  static Sheet _hojaConEncabezados(
      Excel excel, String nombre, List<String> encabezados) {
    final hoja = excel[nombre]; // la crea si no existe
    if (hoja.maxRows == 0) {
      hoja.appendRow(encabezados.map<CellValue?>(TextCellValue.new).toList());
    }
    return hoja;
  }

  static Map<String, int> _indiceEncabezados(Sheet hoja) {
    final mapa = <String, int>{};
    if (hoja.maxRows == 0) return mapa;
    final encabezados = hoja.rows.first;
    for (var i = 0; i < encabezados.length; i++) {
      final t = _texto(encabezados[i]?.value).trim();
      if (t.isNotEmpty) mapa[t] = i;
    }
    return mapa;
  }

  static List<_Fila> _filas(Excel excel, String nombreHoja) {
    final hoja = excel.tables[nombreHoja];
    if (hoja == null || hoja.maxRows < 2) return const [];
    final cols = _indiceEncabezados(hoja);
    final filas = hoja.rows;
    final salida = <_Fila>[];
    for (var i = 1; i < filas.length; i++) {
      final fila = filas[i];
      if (fila.every((c) => c?.value == null)) continue;
      final valores = <String, CellValue?>{};
      cols.forEach((nombre, j) {
        valores[nombre] = j < fila.length ? fila[j]?.value : null;
      });
      salida.add(_Fila(i, valores));
    }
    return salida;
  }

  static bool _esSi(String t) {
    final v = t.trim().toLowerCase();
    return v == 'si' || v == 'sí' || v == 'x' || v == 'true' || v == '1';
  }

  static String _dos(int n) => n.toString().padLeft(2, '0');

  static String _texto(CellValue? v) {
    switch (v) {
      case null:
        return '';
      case IntCellValue(:final value):
        return value.toString();
      case DoubleCellValue(:final value):
        return value == value.roundToDouble()
            ? value.toInt().toString()
            : value.toString();
      case DateCellValue(:final year, :final month, :final day):
        return '$year-${_dos(month)}-${_dos(day)}';
      case DateTimeCellValue(:final year, :final month, :final day):
        return '$year-${_dos(month)}-${_dos(day)}';
      case BoolCellValue(:final value):
        return value ? 'SI' : 'NO';
      default:
        // TextCellValue, FormulaCellValue, TimeCellValue
        return v.toString();
    }
  }

  static double? _numero(CellValue? v) {
    switch (v) {
      case null:
        return null;
      case IntCellValue(:final value):
        return value.toDouble();
      case DoubleCellValue(:final value):
        return value;
      default:
        final t = _texto(v).replaceAll('S/', '').replaceAll(',', '').trim();
        if (t.endsWith('%')) {
          final n = double.tryParse(t.substring(0, t.length - 1).trim());
          return n == null ? null : n / 100;
        }
        return double.tryParse(t);
    }
  }

  static DateTime? _fecha(CellValue? v) {
    switch (v) {
      case null:
        return null;
      case DateCellValue(:final year, :final month, :final day):
        return DateTime(year, month, day);
      case DateTimeCellValue(:final year, :final month, :final day):
        return DateTime(year, month, day);
      case IntCellValue(:final value):
        return _desdeSerialExcel(value.toDouble());
      case DoubleCellValue(:final value):
        return _desdeSerialExcel(value);
      default:
        final t = _texto(v).trim();
        final iso = DateTime.tryParse(t);
        if (iso != null) return DateTime(iso.year, iso.month, iso.day);
        // dd/mm/aaaa
        final partes = t.split('/');
        if (partes.length == 3) {
          final d = int.tryParse(partes[0]);
          final m = int.tryParse(partes[1]);
          final a = int.tryParse(partes[2]);
          if (d != null && m != null && a != null) return DateTime(a, m, d);
        }
        return null;
    }
  }

  static DateTime _desdeSerialExcel(double serial) =>
      DateTime(1899, 12, 30).add(Duration(days: serial.floor()));
}

class _Fila {
  _Fila(this.indice, this._valores);

  /// Índice de la fila en la hoja (0 = encabezados).
  final int indice;
  final Map<String, CellValue?> _valores;

  String texto(String col) =>
      FinanzasExcelMapper._texto(_valores[col]).trim();
  double? numero(String col) => FinanzasExcelMapper._numero(_valores[col]);
  DateTime? fecha(String col) => FinanzasExcelMapper._fecha(_valores[col]);
}
