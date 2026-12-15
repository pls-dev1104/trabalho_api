import 'package:material_ui/material_ui.dart';
import '../models/apod.dart';
import '../services/nasa_service.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NasaService _nasaService = NasaService();
  late Future<List<Apod>> _apodFuture;

  @override
  void initState() {
    super.initState();
    _apodFuture = _fetchOnlyImages();
  }

  // Função que busca na API e filtra apenas as imagens
  Future<List<Apod>> _fetchOnlyImages() async {
    // Pede 20 itens para a API, pois alguns serão descartados por serem vídeos
    final allApods = await _nasaService.fetchApodList(perPage: 20);
    
    // Filtra a lista, mantendo apenas o que for imagem
    return allApods.where((apod) => apod.mediaType == 'image').toList();
  }

  Future<void> _refresh() async {
    setState(() {
      _apodFuture = _fetchOnlyImages();
    });
    try {
      await _apodFuture;
    } catch (_) {
      // Erros são tratados pelo FutureBuilder.
    }
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FavoritesScreen()),
    );
  }

  void _openDetail(Apod apod) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(apod: apod)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AstroFavs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Meus favoritos',
            onPressed: _openFavorites,
          ),
        ],
      ),
      body: FutureBuilder<List<Apod>>(
        future: _apodFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'Não foi possível carregar as imagens.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                      onPressed: _refresh,
                    ),
                  ],
                ),
              ),
            );
          }

          final apods = snapshot.data ?? [];
          if (apods.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.nights_stay, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Nenhuma imagem encontrada.'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: apods.length,
              itemBuilder: (context, index) {
                final apod = apods[index];
                return _ApodCard(
                  apod: apod,
                  onTap: () => _openDetail(apod),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Card individual com thumbnail, título e data.
class _ApodCard extends StatelessWidget {
  final Apod apod;
  final VoidCallback onTap;

  const _ApodCard({required this.apod, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  // Como já filtramos, sempre será uma imagem
                  child: Image.network(
                    apod.hdurl ?? apod.url,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image,
                          size: 32, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      apod.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          apod.date,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}