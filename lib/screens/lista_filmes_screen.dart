import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/filme.dart';
import '../services/filme_service.dart';

class ListaFilmesScreen extends StatefulWidget {
  const ListaFilmesScreen({super.key});

  @override
  State<ListaFilmesScreen> createState() => _ListaFilmesScreenState();
}

class _ListaFilmesScreenState extends State<ListaFilmesScreen> {
  final FilmeService _filmeService = FilmeService();
  late Future<List<Filme>> _futureFilmes;

  @override
  void initState() {
    super.initState();
    _futureFilmes = _filmeService.buscarFilmes();
  }

  Future<void> _recarregarFilmes() async {
    setState(() {
      _futureFilmes = _filmeService.buscarFilmes();
    });
    await _futureFilmes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Filmes (REST API)'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Recarregar lista',
            icon: const Icon(Icons.refresh),
            onPressed: _recarregarFilmes,
          ),
        ],
      ),
      body: Center(
        // Limita a largura máxima para ficar bem alinhado em telas largas de navegador
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: FutureBuilder<List<Filme>>(
            future: _futureFilmes,
            builder: (context, snapshot) {
              // 1. Indicador de progresso
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Buscando catálogo de filmes...'),
                  ],
                );
              }

              // 2. Tratamento amigável de erro
              if (snapshot.hasError) {
                final erro = snapshot.error.toString().replaceFirst('Exception: ', '');
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off, size: 64, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text(
                        erro,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _recarregarFilmes,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tentar Novamente'),
                      ),
                    ],
                  ),
                );
              }

              // 3. ListView dinâmica + Pull-to-Refresh (funciona com mouse na Web)
              final filmes = snapshot.data ?? [];
              if (filmes.isEmpty) {
                return const Text('Nenhum filme encontrado.');
              }

              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                  },
                ),
                child: RefreshIndicator(
                  onRefresh: _recarregarFilmes,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filmes.length,
                    itemBuilder: (context, index) {
                      final filme = filmes[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  filme.posterUrl,
                                  width: 90,
                                  height: 130,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 90,
                                    height: 130,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.movie, size: 32),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      filme.titulo,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Diretor: ${filme.diretor} • Ano: ${filme.anoLancamento}',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.amber, size: 18),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Avaliação: ${filme.pontuacao}/100',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      filme.descricao,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13.5),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}