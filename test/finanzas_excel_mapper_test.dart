import 'dart:io';

import 'package:excel/excel.dart';
import 'package:finanzas_jeff/data/mappers/finanzas_excel_mapper.dart';
import 'package:finanzas_jeff/data/models/finanzas_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<int> plantilla;

  setUpAll(() {
    plantilla = File('assets/Finanzas_Jeff.xlsx').readAsBytesSync();
  });

  test('lee la plantilla', () {
    final d = FinanzasExcelMapper.leer(plantilla);
    expect(d.ingreso(Escenario.actual), 6900);
    expect(d.deudas, isNotEmpty);
    expect(d.plan.length, 10);
    expect(d.presupuesto.first.categoria, 'Comida');
    expect(d.totalDeudaTarjetas(), closeTo(29651.07, 0.01));
  });

  test('agrega y elimina un gasto', () {
    final excel = Excel.decodeBytes(plantilla);
    final g = Gasto(
      id: 'test-1',
      fecha: DateTime(2026, 12, 5),
      categoria: 'Transporte',
      descripcion: 'Taxi',
      monto: 12.5,
      metodo: 'Efectivo',
    );
    FinanzasExcelMapper.agregarGasto(excel, g);
    var d = FinanzasExcelMapper.leer(excel.save()!);
    expect(d.gastos.any((x) => x.id == 'test-1' && x.monto == 12.5), isTrue);

    final excel2 = Excel.decodeBytes(excel.save()!);
    expect(FinanzasExcelMapper.eliminarPorId(
        excel2, FinanzasExcelMapper.hojaGastos, 'test-1'), isTrue);
    d = FinanzasExcelMapper.leer(excel2.save()!);
    expect(d.gastos.any((x) => x.id == 'test-1'), isFalse);
  });

  test('marca una acción del plan', () {
    final excel = Excel.decodeBytes(plantilla);
    final accion = FinanzasExcelMapper.leer(plantilla).plan.first.accion;
    expect(FinanzasExcelMapper.marcarAccion(excel, accion, true), isTrue);
    final d = FinanzasExcelMapper.leer(excel.save()!);
    expect(d.plan.first.hecho, isTrue);
  });

  test('actualiza una deuda existente sin duplicarla', () {
    final excel = Excel.decodeBytes(plantilla);
    const nombre = 'Visa ****1714 – revolvente';
    final totalAntes = FinanzasExcelMapper.leer(plantilla).deudas.length;

    FinanzasExcelMapper.actualizarDeuda(
      excel,
      const Deuda(nombre: nombre, tipo: 'Tarjeta', saldo: 7000, tea: 0.65),
    );
    final d = FinanzasExcelMapper.leer(excel.save()!);

    expect(d.deudas.length, totalAntes);
    final actualizada = d.deudas.firstWhere((x) => x.nombre == nombre);
    expect(actualizada.saldo, 7000);
    expect(actualizada.tea, 0.65);
  });

  test('agrega una deuda nueva si el nombre no existe', () {
    final excel = Excel.decodeBytes(plantilla);
    final totalAntes = FinanzasExcelMapper.leer(plantilla).deudas.length;

    FinanzasExcelMapper.actualizarDeuda(
      excel,
      const Deuda(nombre: 'Deuda nueva de prueba', tipo: 'Préstamo', saldo: 500),
    );
    final d = FinanzasExcelMapper.leer(excel.save()!);

    expect(d.deudas.length, totalAntes + 1);
    expect(d.deudas.any((x) => x.nombre == 'Deuda nueva de prueba'), isTrue);
  });

  test('agrega una entrada al historial de deudas', () {
    final excel = Excel.decodeBytes(plantilla);
    final h = HistorialDeudaEntry(
      id: 'h-test-1',
      fecha: DateTime(2026, 12, 1),
      deuda: 'Visa ****1714 – revolvente',
      saldo: 7000,
      tea: 0.65,
    );
    FinanzasExcelMapper.agregarHistorialDeuda(excel, h);
    final d = FinanzasExcelMapper.leer(excel.save()!);

    final historial = d.historialDe('Visa ****1714 – revolvente');
    expect(historial, hasLength(1));
    expect(historial.first.saldo, 7000);
  });

  test('subir el mismo mes dos veces reemplaza el punto, no lo duplica', () {
    final excel = Excel.decodeBytes(plantilla);
    const nombre = 'Visa ****1714 – revolvente';

    FinanzasExcelMapper.agregarHistorialDeuda(
      excel,
      HistorialDeudaEntry(
        id: 'h-test-1',
        fecha: DateTime(2026, 12, 5),
        deuda: nombre,
        saldo: 7000,
      ),
    );
    // Mismo mes (diciembre 2026), otro día y otro saldo: debe reemplazar.
    FinanzasExcelMapper.agregarHistorialDeuda(
      excel,
      HistorialDeudaEntry(
        id: 'h-test-2',
        fecha: DateTime(2026, 12, 20),
        deuda: nombre,
        saldo: 7200,
      ),
    );
    final d = FinanzasExcelMapper.leer(excel.save()!);

    final historial = d.historialDe(nombre);
    expect(historial, hasLength(1));
    expect(historial.first.saldo, 7200);
  });

  test('historialTotalAnual suma el último punto de cada deuda por año', () {
    final excel = Excel.decodeBytes(plantilla);
    const deudaA = 'Visa ****1714 – revolvente';
    const deudaB = 'Platinum ****5717 – revolvente';

    for (final h in [
      HistorialDeudaEntry(
          id: '1', fecha: DateTime(2025, 6, 1), deuda: deudaA, saldo: 1000),
      HistorialDeudaEntry(
          id: '2', fecha: DateTime(2025, 12, 1), deuda: deudaA, saldo: 1200),
      HistorialDeudaEntry(
          id: '3', fecha: DateTime(2025, 12, 1), deuda: deudaB, saldo: 2000),
      HistorialDeudaEntry(
          id: '4', fecha: DateTime(2026, 12, 1), deuda: deudaA, saldo: 1500),
    ]) {
      FinanzasExcelMapper.agregarHistorialDeuda(excel, h);
    }
    final d = FinanzasExcelMapper.leer(excel.save()!);

    final porAnio = d.historialTotalAnual();
    expect(porAnio, [
      (2025, 1200.0 + 2000.0),
      (2026, 1500.0),
    ]);
  });
}
