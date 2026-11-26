import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/filme.dart';

class FilmeService {
  static const String _url = 'https://ghibliapi.vercel.app/films';

  Future<List<Filme>> buscarFilmes() async {
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> dadosJson = jsonDecode(utf8.decode(response.bodyBytes));
        return dadosJson.map((item) => Filme.fromJson(item)).toList();
      } else {
        throw Exception('Erro ao carregar filmes (Código: ${response.statusCode}).');
      }
    } on http.ClientException {
      throw Exception('Falha de conexão. Verifique sua internet ou o acesso à API.');
    } on TimeoutException {
      throw Exception('Tempo limite esgotado. O servidor demorou para responder.');
    } on FormatException {
      throw Exception('Erro ao decodificar os dados recebidos da API.');
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }
}