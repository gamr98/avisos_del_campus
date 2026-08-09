import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/aviso.dart';

enum NetworkSimulation { none, sinConexion, errorServidor }

class ApiException implements Exception {
  final String mensajeAmigable;
  ApiException(this.mensajeAmigable);
}

class ApiService {
  static const String _endpoint = 'https://jsonplaceholder.typicode.com/posts';

  NetworkSimulation debugSimulation = NetworkSimulation.none;

  Future<List<Aviso>> fetchAvisos() async {
    if (debugSimulation == NetworkSimulation.sinConexion) {
      await Future.delayed(const Duration(milliseconds: 600));
      throw ApiException(
          'No hay conexión a internet. Revisa tu red y vuelve a intentarlo.');
    }
    if (debugSimulation == NetworkSimulation.errorServidor) {
      await Future.delayed(const Duration(milliseconds: 600));
      throw ApiException(
          'El servidor no respondió a tiempo. Inténtalo más tarde.');
    }

    try {
      final response = await http
          .get(Uri.parse(_endpoint))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .take(10)
            .map((e) => Aviso.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
            'El servidor respondió con un error (código ${response.statusCode}). Inténtalo más tarde.');
      }
    } on SocketException {
      throw ApiException(
          'No hay conexión a internet. Revisa tu red y vuelve a intentarlo.');
    } on TimeoutException {
      throw ApiException(
          'La conexión tardó demasiado en responder. Inténtalo de nuevo.');
    } on FormatException {
      throw ApiException('Se recibió una respuesta inválida del servidor.');
    } catch (_) {
      throw ApiException('Ocurrió un error inesperado. Inténtalo de nuevo.');
    }
  }
}
