import 'dart:io';

import 'package:app_recetas/models/recipe.dart';
import 'package:app_recetas/services/recipe.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class EditRecipeScreen extends StatefulWidget {
  const EditRecipeScreen({super.key});

  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}

class _EditRecipeScreenState extends State<EditRecipeScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController stepsController = TextEditingController();
  final TextEditingController newIngredientController = TextEditingController();

  String? category;
  String? difficulty;
  List<String> ingredients = [];

  final ImagePicker _picker = ImagePicker();
  XFile? _image;

  bool initialized = false;

  Future<void> pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery, // o camera
    );

    if (picked != null) {
      setState(() {
        _image = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Receta receta = ModalRoute.of(context)!.settings.arguments as Receta;

    if (!initialized) {
      titleController.text = receta.title;
      timeController.text = receta.time;
      stepsController.text = receta.steps;
      category = receta.category;
      difficulty = receta.difficulty;
      ingredients = receta.ingredients;
      initialized = true;
    }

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
                GestureDetector(
                  onTap: pickImage,
                  child: _image == null
                      ? Container(
                          height: 140,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt, size: 40),
                              SizedBox(height: 8),
                              Text("Cambiar foto"),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            File(_image!.path),
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // 📝 TITLE
                Text("Titulo de la receta"),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: "Título de la receta",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Text("Duración (en minutos)"),
                TextField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  controller: timeController,
                  decoration: InputDecoration(
                    hintText: "Duración (en minutos)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  initialValue: difficulty,
                  decoration: InputDecoration(
                    labelText: "Dificultad",
                    labelStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "easy", child: Text("Fácil")),
                    DropdownMenuItem(value: "middle", child: Text("Media")),
                    DropdownMenuItem(value: "hard", child: Text("Difícil")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      difficulty = value;
                    });
                  },
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(
                    labelText: "Categoría",
                    labelStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "desserts", child: Text("Postres")),
                    DropdownMenuItem(
                      value: "breakfast",
                      child: Text("Desayuno"),
                    ),
                    DropdownMenuItem(value: "drinks", child: Text("Bebidas")),
                    DropdownMenuItem(value: "fast", child: Text("Rápido")),
                    DropdownMenuItem(value: "vegan", child: Text("Vegano")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      category = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  "Ingredientes",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  children: ingredients.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Chip(
                        backgroundColor: Colors.grey[300],
                        label: Text(item),
                        onDeleted: () {
                          setState(() {
                            ingredients.remove(item);
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: () => _mostrarDialogo(context),
                  style: ButtonStyle(
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                  child: const Text(
                    "Añadir ingrediente",
                    style: TextStyle(color: Color(0xFFFF7A59)),
                  ),
                ),

                const SizedBox(height: 10),

                // 📄 STEPS
                TextField(
                  controller: stepsController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: "Pasos de Preparación",
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    hintText: "Escribe los pasos aquí...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                    labelStyle: TextStyle(color: Colors.black),
                  ),
                ),

                const SizedBox(height: 20),

                // 💾 SAVE BUTTON
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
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
                    onPressed: () => _guardarReceta(receta.id),
                    icon: const Icon(Icons.check),
                    label: const Text(
                      "Guardar Cambios",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _guardarReceta(int idRecipe) async {
    String title = titleController.text;
    String time = timeController.text;
    String category = this.category ?? "";
    String difficulty = this.difficulty ?? "";
    List<String> ingredients = this.ingredients;
    String steps = stepsController.text;

    if (title.isEmpty ||
        time.isEmpty ||
        category.isEmpty ||
        difficulty.isEmpty ||
        ingredients.isEmpty ||
        steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, completa todos los campos")),
      );
      return;
    }

    Receta receta = Receta(
      id: idRecipe,
      title: title,
      time: time,
      category: category,
      difficulty: difficulty,
      ingredients: ingredients,
      steps: steps,
      imagePath: _image?.path ?? "",
    );

    try {
      await editarReceta(receta);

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
      ).showSnackBar(SnackBar(content: Text("Error al guardar receta: $e")));
      return;
    }
  }

  void _mostrarDialogo(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text("Nuevo Ingrediente"),
          content: TextSelectionTheme(
            data: TextSelectionThemeData(
              selectionColor: const Color(0xFFFF7A59).withValues(alpha: 0.3),
              selectionHandleColor: const Color(0xFFFF7A59),
              cursorColor: const Color(0xFFFF7A59),
            ),
            child: TextField(
              controller: newIngredientController,
              decoration: InputDecoration(
                hintText: "Ej: 1 Taza de Azúcar",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                    color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      newIngredientController.clear();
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
                    onPressed: () {
                      setState(() {
                        String newIngredient = newIngredientController.text;
                        ingredients.add(newIngredient);
                        newIngredientController.clear();
                      });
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
                      "Agregar",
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
