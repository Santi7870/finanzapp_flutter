import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movimiento.dart';

class FinanzasProvider extends ChangeNotifier {
  static const _storageKey = 'movimientos';

  final List<Movimiento> _movimientos = [];

  List<Movimiento> get movimientos => List.unmodifiable(_movimientos);

  double get balance {
    double total = 0;
    for (var m in _movimientos) {
      if (m.tipo == TipoMovimiento.ingreso) {
        total += m.monto;
      } else {
        total -= m.monto;
      }
    }
    return total;
  }

  FinanzasProvider() {
    _cargarMovimientos();
  }

  // ---------- CRUD ----------

  void agregarMovimiento(Movimiento movimiento) {
    _movimientos.add(movimiento);
    _guardarMovimientos();
    notifyListeners();
  }

  void eliminarMovimiento(Movimiento movimiento) {
    _movimientos.remove(movimiento);
    _guardarMovimientos();
    notifyListeners();
  }

  // ---------- PERSISTENCIA ----------

  Future<void> _guardarMovimientos() async {
    final prefs = await SharedPreferences.getInstance();

    final listaJson = _movimientos
        .map((m) => jsonEncode(m.toJson()))
        .toList();

    await prefs.setStringList(_storageKey, listaJson);
  }

  Future<void> _cargarMovimientos() async {
    final prefs = await SharedPreferences.getInstance();
    final listaJson = prefs.getStringList(_storageKey);

    if (listaJson == null) return;

    _movimientos.clear();
    _movimientos.addAll(
      listaJson.map(
            (item) => Movimiento.fromJson(jsonDecode(item)),
      ),
    );

    notifyListeners();
  }

  double get totalIngresos {
    return _movimientos
        .where((m) => m.tipo == TipoMovimiento.ingreso)
        .fold(0, (sum, m) => sum + m.monto);
  }

  double get totalGastos {
    return _movimientos
        .where((m) => m.tipo == TipoMovimiento.gasto)
        .fold(0, (sum, m) => sum + m.monto);
  }

}
