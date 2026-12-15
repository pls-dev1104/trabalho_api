import 'package:material_ui/material_ui.dart';
import '../models/apod.dart';
import '../services/storage_service.dart';

class DetailScreen extends StatefulWidget {
  final Apod apod;

  const DetailScreen({super.key, required this.apod});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final StorageService _storageService = StorageService();

  bool _isSaving = false;
  bool _isSaved = false;

  Future<void> _saveFavorite() async {
    setState(() => _isSaving = true);
    try {
      await _storageService.saveFavorite(widget.apod);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isSaved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Favorito salvo com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apod = widget.apod;
    final imageUrl = apod.hdurl ?? apod.url;
    final isImage = apod.mediaType == 'image';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visualizar Imagem'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Imagem ocupando todo o espaço disponível
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. A Imagem (no fundo)
                  Center(
                    child: isImage
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (_, __, ___) => const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image,
                                      size: 64, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Imagem indisponível'),
                                ],
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            width: double.infinity,
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.movie,
                                      size: 64, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Vídeo (não suportado nesta tela)'),
                                ],
                              ),
                            ),
                          ),
                  ),

                  // 2. O Texto sobreposto (em cima da imagem)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        // Cria um degradê escuro para dar contraste ao texto
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        apod.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 3.0,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Botão de salvar fixo na parte inferior
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isSaved ? Icons.favorite : Icons.favorite_border,
                        ),
                  label: Text(
                    _isSaved ? 'Salvo nos favoritos' : 'Salvar Favorito',
                    style: const TextStyle(fontSize: 16),
                  ),
                  onPressed: (_isSaving || _isSaved) ? null : _saveFavorite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}