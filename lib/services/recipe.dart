import 'dart:convert';
import 'package:app_recetas/models/recipe.dart';
import 'package:app_recetas/services/auth.dart';
import 'package:http/http.dart' as http;
import 'package:app_recetas/config/constants.dart';

String getDifficultyText(String difficulty) {
  switch (difficulty) {
    case "easy":
      return "Fácil";
    case "middle":
      return "Media";
    case "hard":
      return "Difícil";
    default:
      return difficulty;
  }
}

String getCategory(String category) {
  switch (category) {
    case "breakfast":
      return "Desayuno";
    case "vegan":
      return "Vegano";
    case "fast":
      return "Rápido";
    case "desserts":
      return "Postres";
    case "drinks":
      return "Bebidas";
    default:
      return category;
  }
}

Future<List<dynamic>> obtenerRecetas() async {
  final url = Uri.parse("${ApiConstants.baseUrl}/recipe/");

  final response = await http.get(
    url,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al cargar recetas: ${response.body}');
  }
}

Future<List<dynamic>> obtenerRecetasPorCategoria(String category) async {
  final url = Uri.parse("${ApiConstants.baseUrl}/recipe?category=$category");

  final response = await http.get(
    url,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al cargar recetas: ${response.body}');
  }
}

Future<List<dynamic>> obtenerRecetasPorBusqueda(String value) async {
  final url = Uri.parse("${ApiConstants.baseUrl}/recipe?search=$value");

  final response = await http.get(
    url,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al cargar recetas: ${response.body}');
  }
}

Future<void> crearReceta(Receta receta) async {
  var request = http.MultipartRequest(
    'POST',
    Uri.parse("${ApiConstants.baseUrl}/recipe/create/"),
  );

  request.headers.addAll({'Authorization': 'Bearer ${await getToken()}'});

  request.fields["name"] = receta.title;
  request.fields["time"] = receta.time;
  request.fields["difficulty"] = receta.difficulty;
  request.fields["category"] = receta.category;
  request.fields["ingredients"] = receta.ingredients.toString();
  request.fields["description"] = receta.steps;

  request.files.add(
    await http.MultipartFile.fromPath('image', receta.imagePath),
  );

  var response = await request.send();
  var responseBody = await http.Response.fromStream(response);

  if (responseBody.statusCode == 200) {
    return;
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al crear receta: ${responseBody.body}');
  }
}

Future<void> editarReceta(Receta receta) async {
  var request = http.MultipartRequest(
    'PUT',
    Uri.parse("${ApiConstants.baseUrl}/recipe/edit/"),
  );

  request.headers.addAll({'Authorization': 'Bearer ${await getToken()}'});

  request.fields["id"] = receta.id.toString();
  request.fields["name"] = receta.title;
  request.fields["time"] = receta.time;
  request.fields["difficulty"] = receta.difficulty;
  request.fields["category"] = receta.category;
  request.fields["ingredients"] = receta.ingredients.toString();
  request.fields["description"] = receta.steps;

  if (receta.imagePath != "") {
    request.files.add(
      await http.MultipartFile.fromPath('image', receta.imagePath),
    );
  }

  var response = await request.send();
  var responseBody = await http.Response.fromStream(response);

  if (responseBody.statusCode == 200) {
    return;
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al guardar receta: ${responseBody.body}');
  }
}

Future<Receta> obtenerReceta(int id) async {
  final uri = Uri.parse("${ApiConstants.baseUrl}/recipe?id=$id");

  final response = await http.get(
    uri,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body)[0];
    return Receta(
      id: data['id'],
      title: data['name'],
      time: data['time'],
      difficulty: data['difficulty'],
      category: data['category'],
      ingredients: List<String>.from(
        data['ingredients'].replaceAll('[', '').replaceAll(']', '').split(','),
      ),
      steps: data['description'],
      imagePath: data['image'],
      canEdit: data['can_edit'],
      canDelete: data['can_delete']
    );
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al buscar receta: ${response.body}');
  }
}

Future<void> eliminarReceta(int id) async {
  final uri = Uri.parse("${ApiConstants.baseUrl}/recipe/delete/");

  final response = await http.delete(
    uri,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
    body: {"id": id.toString()},
  );

  if (response.statusCode == 200) {
    return;
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al eliminar receta: ${response.body}');
  }
}

Future<void> likeReceta(int id) async {
  final uri = Uri.parse("${ApiConstants.baseUrl}/recipe/like/$id");

  final response = await http.get(
    uri,
    headers: {'Authorization': 'Bearer ${await getToken()}'},
  );

  if (response.statusCode == 200) {
    return;
  } else if (response.statusCode == 401) {
    throw Exception('token_not_valid');
  } else {
    throw Exception('Error al likear receta: ${response.body}');
  }
}
