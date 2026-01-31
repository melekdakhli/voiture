import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  ApiException(this.statusCode, this.message, [this.errors]);

  @override
  String toString() {
    if (errors != null && errors!.isNotEmpty) {
      final errorMessages = <String>[];
      errors!.forEach((key, value) {
        if (value is List) {
          errorMessages.addAll(value.map((e) => '$key: $e'));
        } else {
          errorMessages.add('$key: $value');
        }
      });
      return errorMessages.join('\n');
    }
    return message;
  }
}

class ApiService {
  // Base URL de l'API - Modifiez selon votre environnement
  // Pour Android Emulator: http://10.0.2.2:8000/api
  // Pour iOS Simulator: http://127.0.0.1:8000/api
  // static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const String baseUrl = 'http://10.172.132.80:8000/api';
  //  static const String baseUrl = 'http://10.0.2.2:8000/api';
  // static const bool useEmulator = true;
  // static const String baseUrl = 'http://10.89.253.80:8000/api';
  // Récupérer le token d'authentification
  static Future<String?> _getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final useSecureStorage = prefs.getBool('use_secure_storage') ?? false;

      if (useSecureStorage) {
        const storage = FlutterSecureStorage();
        return await storage.read(key: 'access_token');
      }
      return prefs.getString('access_token');
    } catch (e) {
      print('Erreur récupération token: $e');
      return null;
    }
  }

  // Récupérer les informations de l'utilisateur connecté
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await get('user');
  }

  // Headers avec authentification
  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET request
  static Future<Map<String, dynamic>?> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Erreur GET $endpoint: ${response.statusCode}');
        print('Réponse: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Erreur réseau GET $endpoint: $e');
      return null;
    }
  }

  // POST request
  static Future<Map<String, dynamic>?> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('Erreur POST $endpoint: ${response.statusCode}');
        print('Réponse: ${response.body}');

        // Essayer de parser les erreurs de validation Laravel
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody is Map<String, dynamic>) {
            if (errorBody.containsKey('errors')) {
              throw ApiException(
                response.statusCode,
                errorBody['message'] ?? 'Erreur de validation',
                errorBody['errors'],
              );
            } else if (errorBody.containsKey('message')) {
              throw ApiException(response.statusCode, errorBody['message']);
            }
          }
        } catch (e) {
          if (e is ApiException) rethrow;
        }

        throw ApiException(
          response.statusCode,
          'Erreur lors de la requête (${response.statusCode})',
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      print('Erreur réseau POST $endpoint: $e');
      throw ApiException(0, 'Erreur de connexion: ${e.toString()}');
    }
  }

  // PUT request
  static Future<Map<String, dynamic>?> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('Erreur PUT $endpoint: ${response.statusCode}');
        print('Réponse: ${response.body}');

        // Essayer de parser les erreurs de validation Laravel
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody is Map<String, dynamic>) {
            if (errorBody.containsKey('errors')) {
              throw ApiException(
                response.statusCode,
                errorBody['message'] ?? 'Erreur de validation',
                errorBody['errors'],
              );
            } else if (errorBody.containsKey('message')) {
              throw ApiException(response.statusCode, errorBody['message']);
            }
          }
        } catch (e) {
          if (e is ApiException) rethrow;
        }

        throw ApiException(
          response.statusCode,
          'Erreur lors de la requête (${response.statusCode})',
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      print('Erreur réseau PUT $endpoint: $e');
      throw ApiException(0, 'Erreur de connexion: ${e.toString()}');
    }
  }

  // DELETE request
  static Future<bool> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
      );

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print('Erreur réseau DELETE $endpoint: $e');
      return false;
    }
  }

  // GET liste (pour les listes qui retournent un array)
  static Future<List<dynamic>> getList(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded;
        }
        return [];
      } else {
        print('Erreur GET $endpoint: ${response.statusCode}');
        print('Réponse: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Erreur réseau GET $endpoint: $e');
      return [];
    }
  }
}

// Service spécifique pour les Véhicules
class VoitureService {
  static Future<List<dynamic>> getVoitures() async {
    return await ApiService.getList('voitures');
  }

  static Future<Map<String, dynamic>?> createVoiture(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('voitures', data);
  }

  static Future<Map<String, dynamic>?> updateVoiture(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('voitures/$id', data);
  }

  static Future<bool> deleteVoiture(int id) async {
    return await ApiService.delete('voitures/$id');
  }
}

// Service spécifique pour le Carburant
class CarburantService {
  static Future<List<dynamic>> getCarburants() async {
    return await ApiService.getList('carburants');
  }

  static Future<Map<String, dynamic>?> createCarburant(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('carburants', data);
  }

  static Future<Map<String, dynamic>?> updateCarburant(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('carburants/$id', data);
  }

  static Future<bool> deleteCarburant(int id) async {
    return await ApiService.delete('carburants/$id');
  }
}

// Service spécifique pour les Entretiens
class EntretienService {
  static Future<List<dynamic>> getEntretiens() async {
    return await ApiService.getList('entretiens');
  }

  static Future<Map<String, dynamic>?> createEntretien(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('entretiens', data);
  }

  static Future<Map<String, dynamic>?> updateEntretien(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('entretiens/$id', data);
  }

  static Future<bool> deleteEntretien(int id) async {
    return await ApiService.delete('entretiens/$id');
  }
}

// Service spécifique pour le Kilométrage
class KilometrageService {
  static Future<List<dynamic>> getKilometrages() async {
    return await ApiService.getList('kilometrages');
  }

  static Future<Map<String, dynamic>?> createKilometrage(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('kilometrages', data);
  }

  static Future<Map<String, dynamic>?> updateKilometrage(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('kilometrages/$id', data);
  }

  static Future<bool> deleteKilometrage(int id) async {
    return await ApiService.delete('kilometrages/$id');
  }
}

// Service spécifique pour les Transactions
class TransactionService {
  static Future<List<dynamic>> getTransactions() async {
    return await ApiService.getList('transactions');
  }

  static Future<Map<String, dynamic>?> createTransaction(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('transactions', data);
  }

  static Future<Map<String, dynamic>?> updateTransaction(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('transactions/$id', data);
  }

  static Future<bool> deleteTransaction(int id) async {
    return await ApiService.delete('transactions/$id');
  }
}

// Service spécifique pour les Assurances
class AssuranceService {
  static Future<List<dynamic>> getAssurances() async {
    return await ApiService.getList('assurances');
  }

  static Future<Map<String, dynamic>?> createAssurance(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('assurances', data);
  }

  static Future<Map<String, dynamic>?> updateAssurance(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('assurances/$id', data);
  }

  static Future<bool> deleteAssurance(int id) async {
    return await ApiService.delete('assurances/$id');
  }
}

// Service spécifique pour les Cartes Grises
class CarteGriseService {
  static Future<List<dynamic>> getCartes() async {
    return await ApiService.getList('carte-grise');
  }

  static Future<Map<String, dynamic>?> createCarte(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('carte-grise', data);
  }

  static Future<Map<String, dynamic>?> updateCarte(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('carte-grise/$id', data);
  }

  static Future<bool> deleteCarte(int id) async {
    return await ApiService.delete('carte-grise/$id');
  }
}

// Service spécifique pour les Documents Administratifs
class AdministrativeDocumentService {
  static Future<List<dynamic>> getDocuments() async {
    return await ApiService.getList('administrative-documents');
  }

  static Future<Map<String, dynamic>?> createDocument(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('administrative-documents', data);
  }

  static Future<Map<String, dynamic>?> updateDocument(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('administrative-documents/$id', data);
  }

  static Future<bool> deleteDocument(int id) async {
    return await ApiService.delete('administrative-documents/$id');
  }
}
