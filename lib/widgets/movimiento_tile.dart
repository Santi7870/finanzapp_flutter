import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movimiento.dart';
import '../providers/finanzas_provider.dart';

class MovimientoTile extends StatelessWidget {
  final Movimiento movimiento;

  const MovimientoTile({
    super.key,
    required this.movimiento,
  });

  @override
  Widget build(BuildContext context) {
    final esIngreso = movimiento.tipo == TipoMovimiento.ingreso;

    return Dismissible(
      key: ValueKey(movimiento),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        Provider.of<FinanzasProvider>(context, listen: false)
            .eliminarMovimiento(movimiento);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor:
            esIngreso ? Colors.green.shade100 : Colors.red.shade100,
            child: Icon(
              esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
              color: esIngreso ? Colors.green : Colors.red,
            ),
          ),
          title: Text(
            movimiento.descripcion,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            movimiento.fecha.toString().split(' ')[0],
            style: const TextStyle(fontSize: 12),
          ),
          trailing: Text(
            '${esIngreso ? '+' : '-'}\$${movimiento.monto.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: esIngreso ? Colors.green : Colors.red,
            ),
          ),
        ),

      ),
    );
  }
}
