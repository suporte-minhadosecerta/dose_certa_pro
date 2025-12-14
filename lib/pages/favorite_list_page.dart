// lib/pages/favorite_list_page.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/favorite_dose.dart';

class FavoriteListPage extends StatefulWidget {
  const FavoriteListPage({super.key});

  @override
  State<FavoriteListPage> createState() => _FavoriteListPageState();
}

class _FavoriteListPageState extends State<FavoriteListPage> {
  List<FavoriteDose> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('favorites_pro') ?? [];

    final favs = list
        .map(
          (s) => FavoriteDose.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
          ),
        )
        .toList();

    setState(() {
      _favorites = favs;
      _loading = false;
    });
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final list = _favorites
        .map(
          (f) => jsonEncode(f.toJson()),
        )
        .toList();

    await prefs.setStringList('favorites_pro', list);
  }

  Future<void> _confirmDelete(int index) async {
    final fav = _favorites[index];
    final cs = Theme.of(context).colorScheme;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remover favorito'),
          content: Text(
            'Deseja remover o protocolo de "${fav.medicamento}" dos favoritos?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.error,
                foregroundColor: cs.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Remover'),
            ),
          ],
        );
      },
    );

    if (ok == true) {
      setState(() {
        _favorites.removeAt(index);
      });
      await _saveFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum protocolo salvo como favorito ainda.\n\n'
                    'Use o botão de estrela na calculadora para salvar.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _favorites.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    // 👉 INSERE A MENSAGEM PREMIUM NO TOPO
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(
                            bottom: 12, left: 4, right: 4),
                        child: Row(
                          children: [
                            Icon(Icons.swipe_left_alt,
                                size: 20,
                                color: cs.onSurface.withOpacity(0.55)),
                            const SizedBox(width: 6),
                            Text(
                              'Dica: deslize para a esquerda para remover',
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurface.withOpacity(0.65),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final fav = _favorites[index - 1];

                    return Dismissible(
                      key: ValueKey(
                          '${fav.medicamento}_${fav.doseTotal}_$index'),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        await _confirmDelete(index - 1);
                        return false;
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: cs.error.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          color: cs.error,
                        ),
                      ),
                      child: Material(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () =>
                              Navigator.of(context).pop<FavoriteDose>(fav),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.star, color: cs.primary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fav.medicamento,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      if (fav.resumoPeso.isNotEmpty)
                                        Text(
                                          fav.resumoPeso,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color:
                                                cs.onSurface.withOpacity(0.7),
                                          ),
                                        ),
                                      Text(
                                        fav.resumoDose,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                      Text(
                                        fav.resumoVolume,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                      if (fav.doseMaxima != null)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            'Dose máxima: ${fav.doseMaxima!.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: cs.error.withOpacity(0.8),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
