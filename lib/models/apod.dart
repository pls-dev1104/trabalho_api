// models/apod.dart
class Apod {
  final String date;
  final String title;
  final String explanation;
  final String url; // URL da imagem ou página do artigo
  final String? hdurl; // URL da imagem em alta resolução
  final String mediaType;

  Apod({
    required this.date,
    required this.title,
    required this.explanation,
    required this.url,
    this.hdurl,
    required this.mediaType,
  });

  factory Apod.fromJson(Map<String, dynamic> json) {
    return Apod(
      date: json['date'] ?? '',
      title: json['title'] ?? 'Sem título',
      explanation: json['explanation'] ?? '',
      url: json['url'] ?? '',
      hdurl: json['hdurl'],
      mediaType: json['media_type'] ?? 'image',
    );
  }
}