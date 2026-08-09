import 'package:flutter/cupertino.dart';

import '../services/guardados_controller.dart';

class GuardadosScreen extends StatelessWidget {
  final GuardadosController controller;

  const GuardadosScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Mis Guardados'),
      ),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final lista = controller.guardados;
            if (lista.isEmpty) {
              return _vacio();
            }
            return ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, index) {
                final aviso = lista[index];
                return _GuardadoTile(
                  aviso: aviso,
                  onEliminar: () => controller.alternar(aviso),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _vacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.bookmark,
                size: 48, color: CupertinoColors.systemGrey),
            const SizedBox(height: 12),
            const Text(
              'Aún no has guardado avisos',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
            ),
            const SizedBox(height: 6),
            const Text(
              'Toca el ícono de marcador en un aviso para verlo aquí, incluso sin internet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuardadoTile extends StatelessWidget {
  final dynamic aviso;
  final VoidCallback onEliminar;

  const _GuardadoTile({required this.aviso, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: CupertinoColors.separator, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(aviso.titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 4),
                Text(aviso.detalle,
                    style: const TextStyle(
                        color: CupertinoColors.systemGrey, fontSize: 14)),
              ],
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onEliminar,
            child: const Icon(CupertinoIcons.delete,
                color: CupertinoColors.systemRed),
          ),
        ],
      ),
    );
  }
}