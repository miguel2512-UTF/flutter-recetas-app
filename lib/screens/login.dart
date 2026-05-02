import 'package:app_recetas/config/constants.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

void _mostrarError(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(mensaje)),
  );
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  Future<void> login(BuildContext context) async {
    String email = emailController.text.toString();
    String password = passwordController.text.toString();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Todos los campos son obligatorios")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/login/"),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final token = data['access'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        if (!context.mounted) return;
                                                                                       
        Navigator.pushNamed(context, "/home");
      } else {
        if (!context.mounted) return;
        // final error = jsonDecode(response.body);
        _mostrarError(context, "Usuario o contraseña incorrectos");
      }
    } catch (e) {
      debugPrint("Error al iniciar sesión: ${e.toString()}");
      _mostrarError(context, "Error de conexión");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🍴 ICONO
                const Icon(
                  Icons.restaurant,
                  size: 80,
                  color: Color(0xFFFF7A59),
                ),

                const SizedBox(height: 40),

                Text(
                  "Iniciar Sesión",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // 📧 EMAIL
                _buildInput(
                  label: "Correo electrónico",
                  hint: "Correo electrónico",
                  icon: Icons.email,
                  controller: emailController,
                ),

                const SizedBox(height: 20),

                // 🔒 PASSWORD
                _buildInput(
                  label: "Contraseña",
                  hint: "••••••••",
                  icon: Icons.lock,
                  isPassword: true,
                  controller: passwordController,
                ),

                const SizedBox(height: 30),

                // 🔘 BOTÓN
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () => login(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A59),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Entrar",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // 🔵 SOCIAL LOGIN
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: [
                //     _socialButton(Icons.g_mobiledata),
                //     const SizedBox(width: 20),
                //     _socialButton(Icons.apple),
                //   ],
                // ),
                RichText(
                  text: TextSpan(
                    text: '¿No tienes una cuenta? Regístrate ',
                    style: TextStyle(color: Colors.black),
                    children: [
                      TextSpan(
                        text: 'aquí',
                        style: TextStyle(
                          color: const Color(0xFFFF7A59),
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.pushNamed(context, '/register');
                          },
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
  }

  // 🧩 INPUT CUSTOM
  Widget _buildInput({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextSelectionTheme(
          data: TextSelectionThemeData(
            selectionColor: const Color(0xFFFF7A59).withValues(alpha: 0.3),
            selectionHandleColor: const Color(0xFFFF7A59),
            cursorColor: const Color(0xFFFF7A59),
          ),
          child: TextField(
            cursorColor: const Color(0xFFFF7A59),
                  controller: controller,
                  obscureText: isPassword,
                  decoration: InputDecoration(
                    labelText: label,
                    labelStyle: TextStyle(color: Colors.grey),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    hintText: hint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: Icon(icon, color: Colors.grey),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF7A59), // 🔥 color al hacer focus
                        width: 1,
                      ),
                    ),
                    focusColor: Colors.grey,
                    hoverColor: Colors.grey
                  ),
                )
        )
      ],
    );
  }

  // Widget _socialButton(IconData icon) {
  //   return Container(
  //     width: 50,
  //     height: 50,
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       shape: BoxShape.circle,
  //       border: Border.all(color: Colors.grey.shade300),
  //     ),
  //     child: Icon(icon, size: 28),
  //   );
  // }
}