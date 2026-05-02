import 'package:app_recetas/config/constants.dart';
import 'package:app_recetas/models/recipe.dart';
import 'package:app_recetas/services/recipe.dart';
import 'package:flutter/material.dart';

class DetailRecipeScreen extends StatelessWidget {
  const DetailRecipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Receta receta = ModalRoute.of(context)!.settings.arguments as Receta;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: TextSelectionTheme(
        data: TextSelectionThemeData(
          selectionColor: const Color(0xFFFF7A59).withValues(alpha: 0.3),
          selectionHandleColor: const Color(0xFFFF7A59),
          cursorColor: const Color(0xFFFF7A59),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 📷 IMAGE UPLOAD
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    "${ApiConstants.baseUrl}/recipe/photo/${receta.imagePath}",
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),

                const SizedBox(height: 20),

                // 📝 TITLE
                Text(
                  receta.title,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${receta.time} min",
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    const Icon(Icons.bar_chart, size: 16, color: Colors.black),
                    const SizedBox(width: 4),
                    Text(
                      getDifficultyText(receta.difficulty),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Text(
                  "Categoría",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A59),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      getCategory(receta.category),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Ingredientes",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  children: receta.ingredients.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Chip(
                        backgroundColor: Colors.grey[300],
                        label: Text(item),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 10),

                Text(
                  "Pasos de Preparación",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(receta.steps),

                const SizedBox(height: 20),

                // 💾 SAVE BUTTON
                Row(
                  spacing: 8,
                  children: [
                    receta.canEdit
                        ? ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              iconColor: Colors.white,
                              backgroundColor: const Color(0xFFFF7A59),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 25,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () =>
                                _mostrarDialogo(context, receta.id),
                            icon: const Icon(Icons.delete),
                            label: const Text(
                              "Eliminar",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : SizedBox(),
                    receta.canDelete
                        ? ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              iconColor: Colors.white,
                              backgroundColor: const Color(0xFFFF7A59),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 25,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () => {
                              Navigator.pushNamed(
                                context,
                                "/recipe/edit",
                                arguments: receta,
                              ),
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text(
                              "Editar",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : SizedBox(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _eliminarReceta(BuildContext context, int idRecipe) async {
    try {
      await eliminarReceta(idRecipe);

      if (!context.mounted) return;
      Navigator.pushNamed(context, "/home");
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains("token_not_valid")) {
        Navigator.pushNamed(context, "/home");
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al eliminar receta: $e")));
      return;
    }
  }

  void _mostrarDialogo(BuildContext context, int idRecipe) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text("Eliminar Receta"),
          content: TextSelectionTheme(
            data: TextSelectionThemeData(
              selectionColor: const Color(0xFFFF7A59).withValues(alpha: 0.3),
              selectionHandleColor: const Color(0xFFFF7A59),
              cursorColor: const Color(0xFFFF7A59),
            ),
            child: Text("¿Estás seguro de que deseas eliminar esta receta?"),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A59),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Cancelar",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: ElevatedButton(
                    onPressed: () {_eliminarReceta(context, idRecipe);},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A59),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Borrar",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
