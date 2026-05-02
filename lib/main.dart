import 'package:flutter/material.dart';
// import 'screens/home.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'screens/home.dart';
import 'screens/recipe.new.dart';
import 'screens/recipe.detail.dart';
import 'screens/recipe.edit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recetas App',
      home: LoginScreen(),
      routes: {
        "/register": (context) => RegisterScreen(),
        "/home": (context) => HomeScreen(),
        "/recipe/create": (context) => CreateRecipeScreen(),
        "/recipe/detail": (context) => DetailRecipeScreen(),
        "/recipe/edit": (context) => EditRecipeScreen(),
      },
    );
  }
}