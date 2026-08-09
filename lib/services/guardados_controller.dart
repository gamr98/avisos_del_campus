import 'package:flutter/foundation.dart';
import '../models/aviso.dart';
import 'storage_service.dart';

class GuardadosController extends ChangeNotifier {
  final StorageService _storageService;
  List<Aviso> _guardados = [];

  GuardadosController(this._storageService) {
    _cargarInicial();
  }

  List<Aviso> get guardados => _guardados;
  Set<int> get idsGuardados => _guardados.map((a) => a.id).toSet();

  Future<void> _cargarInicial() async {
    _guardados = await _storageService.obtenerGuardados();
    notifyListeners();
  }

  Future<void> alternar(Aviso aviso) async {
    final existe = _guardados.any((a) => a.id == aviso.id);
    if (existe) {
      await _storageService.quitar(aviso.id);
      _guardados.removeWhere((a) => a.id == aviso.id);
    } else {
      await _storageService.guardar(aviso);
      _guardados.add(aviso);
    }
    notifyListeners();
  }
}