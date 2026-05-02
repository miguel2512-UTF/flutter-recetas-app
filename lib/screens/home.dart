import 'package:app_recetas/config/constants.dart';
import 'package:flutter/material.dart';
import 'package:app_recetas/services/recipe.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> recetas = [];
  bool isLoading = true;
  bool isRecetasEmpty = true;
  Set<int> favoritos = {};

  @override
  void initState() {
    super.initState();
    cargarRecetas();
  }

  Future<void> cargarRecetas() async {
    try {
      final data = await obtenerRecetas();

      setState(() {
        recetas = data;
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar recetas: $e")));
      return;
    }
  }

  Future<void> cargarMisRecetas() async {
    try {
      setState(() {
        isLoading = true;
      });

      final data = await obtenerRecetas();

      setState(() {
        recetas = data.where((receta) => receta["can_edit"]).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar recetas: $e")));
      return;
    }
  }

  Future<void> cargarMisRecetasFavoritas() async {
    try {
      setState(() {
        isLoading = true;
      });

      final data = await obtenerRecetas();

      setState(() {
        recetas = data.where((receta) => receta["like"]).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar recetas: $e")));
      return;
    }
  }

  Future<void> cargarRecetasPorCategoria(String category) async {
    try {
      setState(() {
        isLoading = true;
      });

      final data = await obtenerRecetasPorCategoria(category);

      setState(() {
        recetas = data;
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar recetas: $e")));
      return;
    }
  }

  Future<void> cargarRecetasPorBusqueda(String value) async {
    try {
      setState(() {
        isLoading = true;
      });

      final data = await obtenerRecetasPorBusqueda(value);

      setState(() {
        recetas = data;
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/home");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar recetas: $e")));
      return;
    }
  }

  Future<void> _likeReceta(int id) async {
    try {
      await likeReceta(id);

      setState(() {
        if (favoritos.contains(id)) {
          favoritos.remove(id);
        } else {
          favoritos.add(id);
        }
      });
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/home");
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al dar me gusta a la receta: $e")),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, "/recipe/create");
        },
        backgroundColor: const Color(0xFFFF7A59),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Column(
          children: [
            // 🔍 SEARCH BAR
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Buscar recetas...",
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: (value) {
                  cargarRecetasPorBusqueda(value);
                },
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: Wrap(children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Todas", "all"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Mis Recetas", "owned"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Favoritos", "likes"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Desayuno", "breakfast"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Vegano", "vegan"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Rápido", "fast"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Postres", "desserts"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategory("Bebidas", "drinks"),
                ),
              ])
            ),

            isLoading
                ? Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF7A59),
                      ),
                    ),
                  )
                : Expanded(
                    child: recetas.isNotEmpty
                        ? ListView(
                            children: recetas.map((receta) {
                              if (receta['like']) {
                                favoritos.add(receta["id"]);
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildRecipeCard(
                                  idRecipe: receta['id'],
                                  title: receta['name'],
                                  time: receta['time'],
                                  difficulty: receta['difficulty'],
                                  image: receta['image'],
                                ),
                              );
                            }).toList(),
                          )
                        : const Center(
                            child: Text(
                              "No hay recetas disponibles",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategory(String text, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFF7A59),
        borderRadius: BorderRadius.circular(20),
      ),
      child: GestureDetector(
        onTap: () {
          if (value == "all") {
            cargarRecetas();
            return;
          }
          if (value == "owned") {
            cargarMisRecetas();
            return;
          }
          if (value == "likes") {
            cargarMisRecetasFavoritas();
            return;
          }
          cargarRecetasPorCategoria(value);
        },
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void getDetailRecipe(int idRecipe) async {
    try {
      final receta = await obtenerReceta(idRecipe);

      if (!context.mounted) return;
      Navigator.pushNamed(context, "/recipe/detail", arguments: receta);
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/home");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al buscar receta: $e")));
      return;
    }
  }

  // 🍽️ RECIPE CARD
  Widget _buildRecipeCard({
    required int idRecipe,
    required String title,
    required String time,
    required String difficulty,
    required String image,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🖼️ IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              "${ApiConstants.baseUrl}/recipe/photo/$image",
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          // 📄 INFO
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => getDetailRecipe(idRecipe),
                      style: TextButton.styleFrom(padding: EdgeInsets.all(0)),
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _likeReceta(idRecipe),
                      child: Icon(
                        favoritos.contains(idRecipe) ? Icons.favorite : Icons.favorite_border,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "$time min",
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(width: 12),

                    const Icon(Icons.bar_chart, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      getDifficultyText(difficulty),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
