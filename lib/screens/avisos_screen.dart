import 'package:flutter/cupertino.dart';

import '../models/aviso.dart';
import '../services/api_service.dart';
import '../services/guardados_controller.dart';

enum _EstadoPantalla { cargando, error, vacio, datos }

class AvisosScreen extends StatefulWidget {
  final ApiService apiService;
  final GuardadosController controller;

  const AvisosScreen({
    super.key,
    required this.apiService,
    required this.controller,
  });

  @override
  State<AvisosScreen> createState() => _AvisosScreenState();
}

class _AvisosScreenState extends State<AvisosScreen> {
  _EstadoPantalla _estado = _EstadoPantalla.cargando;
  List<Aviso> _avisos = [];
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _cargarAvisos();
  }

  Future<void> _cargarAvisos() async {
    setState(() => _estado = _EstadoPantalla.cargando);
    try {
      final avisos = await widget.apiService.fetchAvisos();
      if (!mounted) return;
      setState(() {
        _avisos = avisos;
        _estado =
            avisos.isEmpty ? _EstadoPantalla.vacio : _EstadoPantalla.datos;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensajeAmigable;
        _estado = _EstadoPantalla.error;
      });
    }
  }

  void _mostrarMenuDepuracion() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Simular escenario de red'),
        message: const Text(
            'Útil para evidenciar el manejo de errores en el informe.'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.apiService.debugSimulation = NetworkSimulation.none;
              _cargarAvisos();
            },
            child: const Text('Conexión normal'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.apiService.debugSimulation =
                  NetworkSimulation.sinConexion;
              _cargarAvisos();
            },
            child: const Text('Simular sin conexión'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.apiService.debugSimulation =
                  NetworkSimulation.errorServidor;
              _cargarAvisos();
            },
            child: const Text('Simular error de servidor'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Avisos del Campus'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _mostrarMenuDepuracion,
          child: const Icon(CupertinoIcons.wifi_slash),
        ),
      ),
      child: SafeArea(child: _construirCuerpo()),
    );
  }

  Widget _construirCuerpo() {
    switch (_estado) {
      case _EstadoPantalla.cargando:
        return const Center(child: CupertinoActivityIndicator(radius: 16));

      case _EstadoPantalla.error:
        return _EstadoMensaje(
          icono: CupertinoIcons.exclamationmark_triangle,
          titulo: 'No se pudieron cargar los avisos',
          mensaje: _mensajeError,
          textoBoton: 'Reintentar',
          onBoton: _cargarAvisos,
        );

      case _EstadoPantalla.vacio:
        return _EstadoMensaje(
          icono: CupertinoIcons.tray,
          titulo: 'Sin datos',
          mensaje: 'Por ahora no hay avisos publicados.',
          textoBoton: 'Actualizar',
          onBoton: _cargarAvisos,
        );

      case _EstadoPantalla.datos:
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final idsGuardados = widget.controller.idsGuardados;
            return CustomScrollView(
              slivers: [
                CupertinoSliverRefreshControl(onRefresh: _cargarAvisos),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final aviso = _avisos[index];
                      final guardado = idsGuardados.contains(aviso.id);
                      return _AvisoTile(
                        aviso: aviso,
                        guardado: guardado,
                        onTap: () => widget.controller.alternar(aviso),
                      );
                    },
                    childCount: _avisos.length,
                  ),
                ),
              ],
            );
          },
        );
    }
  }
}

class _EstadoMensaje extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final String textoBoton;
  final VoidCallback onBoton;

  const _EstadoMensaje({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.textoBoton,
    required this.onBoton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: CupertinoColors.systemGrey),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CupertinoColors.systemGrey, fontSize: 14),
            ),
            const SizedBox(height: 16),
            CupertinoButton.filled(
              onPressed: onBoton,
              child: Text(textoBoton),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvisoTile extends StatelessWidget {
  final Aviso aviso;
  final bool guardado;
  final VoidCallback onTap;

  const _AvisoTile({
    required this.aviso,
    required this.guardado,
    required this.onTap,
  });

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
                Text(
                  aviso.titulo,
                  style:
                      const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  aviso.detalle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: CupertinoColors.systemGrey, fontSize: 14),
                ),
              ],
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onTap,
            child: Icon(
              guardado ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
              color: CupertinoColors.activeBlue,
            ),
          ),
        ],
      ),
    );
  }
}