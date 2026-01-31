import 'package:flutter/material.dart';
import 'package:voyage/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:voyage/services/api_service.dart';

import 'home.page.dart';

class AuthentificationPage extends StatefulWidget {
  const AuthentificationPage({Key? key}) : super(key: key);

  @override
  State<AuthentificationPage> createState() => _AuthentificationPageState();
}

class _AuthentificationPageState extends State<AuthentificationPage> {
  final TextEditingController txtlogin = TextEditingController();
  final TextEditingController txtmdp = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? accessToken;
  String? refreshToken;

  @override
  void initState() {
    super.initState();
    _checkExistingToken();
  }

  Future<void> _checkExistingToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool isConnected = prefs.getBool('connecter') ?? false;

      if (isConnected) {
        // Vérifier si le token existe
        final String? token = await getAccessToken();

        if (token != null && token.isNotEmpty) {
          // Token existe, rediriger vers home
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => Home()),
            );
          }
        }
      }
    } catch (e) {
      // En cas d'erreur, rester sur la page de connexion
      print('Erreur lors de la vérification du token: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color.fromRGBO(4, 92, 165, 1),
              const Color.fromRGBO(3, 155, 229, 1),
              const Color.fromRGBO(100, 181, 246, 1),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: size.height * 0.08),
                  // Logo/Icon Section
                  Container(
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Title Section
                  Text(
                    AppLocalizations.of(context)!.welcomeBack,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.loginToContinue,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: size.height * 0.06),
                  // Form Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email Field
                          TextFormField(
                            controller: txtlogin,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(fontSize: 16),
                            decoration: InputDecoration(
                              prefixIcon: Container(
                                margin: const EdgeInsets.all(8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(
                                    4,
                                    92,
                                    165,
                                    1,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.email_outlined,
                                  color: Color.fromRGBO(4, 92, 165, 1),
                                  size: 20,
                                ),
                              ),
                              labelText: AppLocalizations.of(context)!.email,
                              hintText: AppLocalizations.of(context)!.emailHint,
                              hintStyle: TextStyle(
                                color: Colors.grey.withOpacity(0.6),
                              ),
                              filled: true,
                              fillColor: Colors.grey.withOpacity(0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: const BorderSide(
                                  color: Color.fromRGBO(4, 92, 165, 1),
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Password Field
                          TextFormField(
                            obscureText: _obscurePassword,
                            controller: txtmdp,
                            style: const TextStyle(fontSize: 16),
                            decoration: InputDecoration(
                              prefixIcon: Container(
                                margin: const EdgeInsets.all(8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(
                                    4,
                                    92,
                                    165,
                                    1,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.lock_outlined,
                                  color: Color.fromRGBO(4, 92, 165, 1),
                                  size: 20,
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.grey.withOpacity(0.6),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              labelText: AppLocalizations.of(context)!.password,
                              hintText: AppLocalizations.of(
                                context,
                              )!.passwordHint,
                              hintStyle: TextStyle(
                                color: Colors.grey.withOpacity(0.6),
                              ),
                              filled: true,
                              fillColor: Colors.grey.withOpacity(0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: const BorderSide(
                                  color: Color.fromRGBO(4, 92, 165, 1),
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Login Button
                          SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () {
                                      _onAuth(context);
                                    },
                              style:
                                  ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromRGBO(
                                      4,
                                      92,
                                      165,
                                      1,
                                    ),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    shadowColor: const Color.fromRGBO(
                                      4,
                                      92,
                                      165,
                                      1,
                                    ).withOpacity(0.4),
                                  ).copyWith(
                                    elevation: MaterialStateProperty.all(8),
                                  ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Text(
                                      AppLocalizations.of(context)!.login,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 1,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.newUser,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/inscription');
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.register,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                            decorationThickness: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.05),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onAuth(BuildContext context) async {
    if (txtlogin.text.isEmpty || txtmdp.text.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.fillAllFields)),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('${ApiService.baseUrl}/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': txtlogin.text, 'password': txtmdp.text}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Récupération des tokens dans la réponse
        accessToken = data['access_token'];
        refreshToken =
            data['refresh_token']; // bien récupérer le refresh token aussi

        if (accessToken != null && refreshToken != null) {
          // Stocker les tokens dans le stockage sécurisé
          bool useSecureStorage = true;
          try {
            await _storage.write(key: 'access_token', value: accessToken!);
            await _storage.write(key: 'refresh_token', value: refreshToken!);
          } catch (e) {
            // Si flutter_secure_storage n'est pas disponible, utiliser SharedPreferences
            print(
              'Erreur flutter_secure_storage, utilisation de SharedPreferences: $e',
            );
            useSecureStorage = false;
            final SharedPreferences prefsFallback =
                await SharedPreferences.getInstance();
            await prefsFallback.setString('access_token', accessToken!);
            await prefsFallback.setString('refresh_token', refreshToken!);
          }

          // Stocker aussi dans SharedPreferences pour la connexion
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('login', txtlogin.text);
          await prefs.setBool("connecter", true);
          await prefs.setBool('use_secure_storage', useSecureStorage);

          // Appeler API protégée pour récupérer l'utilisateur
          await fetchUserData(accessToken!);

          // Aller à HomePage avec les données utilisateur

          final bool faceScanDone = prefs.getBool('face_scan_done') ?? false;

          if (context.mounted) {
            // Scan déjà fait - aller directement à Home
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => Home()),
            );
          }
        } else {
          if (context.mounted) {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Token manquant dans la réponse')),
            );
          }
        }
      } else {
        if (context.mounted) {
          setState(() {
            _isLoading = false;
          });
          final message = data['message'] ?? 'Identifiants incorrects';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _isLoading = false;
        });
        String errorMessage = 'Erreur réseau';
        if (e.toString().contains('Failed to fetch') ||
            e.toString().contains('Connection refused')) {
          errorMessage =
              'Impossible de se connecter au serveur.\nVérifiez que le serveur est démarré sur ${ApiService.baseUrl}';
        } else if (e.toString().contains('SocketException')) {
          errorMessage =
              'Erreur de connexion réseau.\nVérifiez que votre téléphone est sur le même Wi-Fi que l\'ordi (${ApiService.baseUrl}).';
        } else {
          errorMessage = 'Erreur réseau : $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> fetchUserData(String token) async {
    if (token.isEmpty) {
      print('Token vide, impossible de récupérer les données utilisateur');
      return;
    }

    try {
      final url = Uri.parse('${ApiService.baseUrl}/user');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        // Stocker les données utilisateur dans SharedPreferences si nécessaire
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        if (userData is Map) {
          // Vous pouvez stocker d'autres informations utilisateur ici
          if (userData.containsKey('email')) {
            await prefs.setString('user_email', userData['email'].toString());
          }
          if (userData.containsKey('name')) {
            await prefs.setString('user_name', userData['name'].toString());
          }
        }
      }
    } catch (e) {
      // Gérer l'erreur silencieusement ou logger
      print('Erreur lors de la récupération des données utilisateur: $e');
    }
  }

  // Méthode helper pour récupérer le token depuis le stockage
  static Future<String?> getAccessToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final useSecureStorage = prefs.getBool('use_secure_storage') ?? false;

    if (useSecureStorage) {
      try {
        const storage = FlutterSecureStorage();
        return await storage.read(key: 'access_token');
      } catch (e) {
        print('Erreur lors de la récupération du token sécurisé: $e');
        // Fallback vers SharedPreferences
        return prefs.getString('access_token');
      }
    } else {
      return prefs.getString('access_token');
    }
  }
}
