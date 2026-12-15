// services/nasa_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/apod.dart';

class NasaService {
  // Chave de API fornecida para o projeto
  static const String _apiKey = 'QnB7cBzBM9kJTrRBkkDbK67qLnfLMDQ6jJPqhfRr';
  static const String _baseUrl = 'https://science.nasa.gov/wp-json/wp/v2/apod-basic';

  /// Busca uma lista de imagens APOD (padrão: 10 mais recentes)
  Future<List<Apod>> fetchApodList({int perPage = 10}) async {
    final uri = Uri.parse('$_baseUrl?per_page=$perPage&api_key=$_apiKey');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Apod.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar APOD: ${response.statusCode}');
    }
  }

  /// Busca a APOD de uma data específica (formato YYMMDD, ex: 260911)
  Future<Apod> fetchApodByDate(String yymmdd) async {
    final uri = Uri.parse('$_baseUrl/$yymmdd?api_key=$_apiKey');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return Apod.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Falha ao carregar APOD para $yymmdd');
    }
  }
}