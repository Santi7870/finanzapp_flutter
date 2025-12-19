import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/resumen_chart.dart';

import '../models/movimiento.dart';
import '../providers/finanzas_provider.dart';
import '../widgets/movimiento_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finanzas = Provider.of<FinanzasProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanzas Personales'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- BALANCE ----------
            _BalanceCard(balance: finanzas.balance),
            const SizedBox(height: 20),

            ResumenChart(
              ingresos: finanzas.totalIngresos,
              gastos: finanzas.totalGastos,
            ),

            const SizedBox(height: 20),


            // ---------- LISTA ----------
            Expanded(
              child: finanzas.movimientos.isEmpty
                  ? const Center(
                child: Text(
                  'No hay movimientos aún',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: finanzas.movimientos.length,
                itemBuilder: (context, index) {
                  final movimiento = finanzas.movimientos[index];
                  return MovimientoTile(movimiento: movimiento);
                },
              ),
            ),
          ],
        ),
      ),

      // ---------- BOTÓN + ----------
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const _FormularioMovimiento(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= BALANCE =================

class _BalanceCard extends StatelessWidget {
  final double balance;

  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    final esPositivo = balance >= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: esPositivo
              ? [Colors.green.shade400, Colors.green.shade700]
              : [Colors.red.shade400, Colors.red.shade700],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balance total',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '\$${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}


// ================= FORMULARIO =================

class _FormularioMovimiento extends StatefulWidget {
  const _FormularioMovimiento();

  @override
  State<_FormularioMovimiento> createState() => _FormularioMovimientoState();
}

class _FormularioMovimientoState extends State<_FormularioMovimiento> {
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();

  TipoMovimiento _tipo = TipoMovimiento.ingreso;

  @override
  Widget build(BuildContext context) {
    final finanzas = Provider.of<FinanzasProvider>(context, listen: false);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nuevo movimiento',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          // Descripción
          TextField(
            controller: _descripcionController,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),

          // Monto
          TextField(
            controller: _montoController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monto',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),

          // Tipo
          DropdownButtonFormField<TipoMovimiento>(
            value: _tipo,
            items: const [
              DropdownMenuItem(
                value: TipoMovimiento.ingreso,
                child: Text('Ingreso'),
              ),
              DropdownMenuItem(
                value: TipoMovimiento.gasto,
                child: Text('Gasto'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _tipo = value!;
              });
            },
            decoration: const InputDecoration(
              labelText: 'Tipo',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),

          // Guardar
          ElevatedButton(
            onPressed: () {
              final descripcion = _descripcionController.text;
              final monto = double.tryParse(_montoController.text) ?? 0;

              if (descripcion.isEmpty || monto <= 0) return;

              finanzas.agregarMovimiento(
                Movimiento(
                  descripcion: descripcion,
                  monto: monto,
                  tipo: _tipo,
                  fecha: DateTime.now(),
                ),
              );

              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
