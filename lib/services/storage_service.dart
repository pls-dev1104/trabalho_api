import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/apod.dart';

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final String _bucketName = 'favoritos_apod'; // Nome do bucket no Supabase

  /// Salva uma APOD como favorita no Storage
  Future<void> saveFavorite(Apod apod) async {
    try {
      // 1. Baixar a imagem (preferencialmente a hdurl)
      final imageUrl = apod.hdurl ?? apod.url;
      final response = await http.get(Uri.parse(imageUrl));
      
      if (response.statusCode != 200) {
        throw Exception('Falha ao baixar imagem da NASA');
      }

      // Pega os bytes da imagem (funciona na Web e Mobile)
      final Uint8List imageBytes = response.bodyBytes;
      final imagePath = 'images/${apod.date}.jpg';

      // 2. Fazer upload da imagem para o bucket
      await _supabase.storage.from(_bucketName).uploadBinary(
        imagePath,
        imageBytes,
        fileOptions: const FileOptions(
          upsert: true,
          contentType: 'image/jpeg',
        ),
      );

      // 3. Criar e fazer upload de um arquivo JSON com os metadados
      final metadata = {
        'date': apod.date,
        'title': apod.title,
        'explanation': apod.explanation,
        'url': apod.url,
        'hdurl': apod.hdurl,
      };
      
      final String jsonString = jsonEncode(metadata);
      final Uint8List jsonBytes = utf8.encode(jsonString); // Converte string para bytes
      final jsonPath = 'metadata/${apod.date}.json';

      await _supabase.storage.from(_bucketName).uploadBinary(
        jsonPath,
        jsonBytes,
        fileOptions: const FileOptions(
          upsert: true,
          contentType: 'application/json',
        ),
      );

    } catch (e) {
      throw Exception('Erro ao salvar favorito: $e');
    }
  }

  /// Lista as URLs públicas de todas as imagens favoritas
  Future<List<String>> listFavorites() async {
    try {
      final List<FileObject> objects = await _supabase.storage.from(_bucketName).list(path: 'images');
      
      // Filtra apenas arquivos de imagem válidos
      final validObjects = objects.where((file) => 
        file.name.endsWith('.jpg') || file.name.endsWith('.png') || file.name.endsWith('.jpeg')
      ).toList();

      return validObjects.map((file) {
        return _supabase.storage.from(_bucketName).getPublicUrl('images/${file.name}');
      }).toList();
    } catch (e) {
      throw Exception('Erro ao listar favoritos: $e');
    }
  }
}