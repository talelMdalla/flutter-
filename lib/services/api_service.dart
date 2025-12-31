import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io'; // Pour File dans upload
import 'dart:typed_data'; // Pour Uint8List (web bytes)
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/worker_model.dart';
import '../models/booking_model.dart';
import '../models/message_model.dart';
import '../models/publication_model.dart';
import '../models/application_model.dart';
import '../models/comment_model.dart';
import '../models/review_model.dart';

class ApiService {
  static const String baseUrl = kIsWeb
      ? 'http://192.168.100.137:8080/api'
      : 'http://192.168.100.137:8080/api';

  static String fileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final baseHost = baseUrl.replaceFirst(RegExp(r'/api\/?$'), '');
    if (path.startsWith('/')) {
      return '$baseHost$path';
    } else {
      return '$baseHost/$path';
    }
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<Map<String, String>> _getHeaders({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> register(UserModel user) async {
    try {
      final headers = await _getHeaders(auth: false);
      print('Debug register: JSON = ${jsonEncode(user.toJson())}');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: headers,
        body: jsonEncode(user.toJson()),
      );
      print(
          'Debug register: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveToken(data['token']);
        return {'success': true, 'user': data['user'], 'token': data['token']};
      } else {
        final errorBody = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Erreur serveur'};
        final message =
            errorBody['message'] ?? 'Erreur: ${response.statusCode}';
        if (message.contains(
            'duplicate key value violates unique constraint "users_email_key"')) {
          return {
            'success': false,
            'message': 'Cet email est déjà utilisé. Choisissez-en un autre.'
          };
        }
        return {'success': false, 'message': message};
      }
    } catch (e) {
      print('Debug register: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final headers = await _getHeaders(auth: false);
      print('Debug login: Email = $email');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      print(
          'Debug login: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveToken(data['token']);
        return {'success': true, 'user': data['user'], 'token': data['token']};
      } else {
        final errorBody = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Erreur serveur'};
        return {
          'success': false,
          'message': errorBody['message'] ?? 'Erreur: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug login: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<List<WorkerModel>> getWorkersByCategory(String category) async {
    try {
      final headers = await _getHeaders(auth: false);
      final response = await http.get(
        Uri.parse('$baseUrl/workers/category/$category'),
        headers: headers,
      );
      print('Debug workers category: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => WorkerModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug workers category: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<List<WorkerModel>> searchWorkers(
      String category, String governorate) async {
    try {
      final headers = await _getHeaders(auth: false);
      final response = await http.get(
        Uri.parse(
            '$baseUrl/workers/search?category=$category&governorate=$governorate'),
        headers: headers,
      );
      print(
          'Debug search workers: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => WorkerModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug search workers: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<WorkerModel> getWorkerById(String id) async {
    try {
      final headers = await _getHeaders(auth: false);
      final response = await http.get(
        Uri.parse('$baseUrl/workers/$id'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WorkerModel.fromJson(data);
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> createBooking(
      BookingModel booking) async {
    try {
      final token = await _getToken();
      if (token == null) return {'success': false, 'message': 'Reconnecte-toi'};
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final response = await http.post(
        Uri.parse('$baseUrl/bookings'),
        headers: headers,
        body: jsonEncode(booking.toJson()),
      );
      print(
          'Debug booking: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'booking': data};
      } else {
        final errorBody = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Erreur serveur'};
        return {
          'success': false,
          'message': errorBody['message'] ?? 'Erreur: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug booking: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  // ✅ Fix : Liste bookings pour client (retourne List<Map> flat, pas BookingModel pour éviter nesting)
  static Future<List<Map<String, dynamic>>> getBookingsByClient(
      String clientEmail) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final encoded = Uri.encodeComponent(clientEmail);
      final uri = Uri.parse('$baseUrl/bookings/client/$encoded');
      final response = await http.get(uri, headers: headers);
      // ✅ Fix : Print safe pour éviter RangeError (substring seulement si longueur >= 500)
      final bodyPreview = response.body.length > 500
          ? response.body.substring(0, 500) + '...'
          : response.body;
      print(
          'Debug bookings client: Status = ${response.statusCode}, Body = $bodyPreview');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => Map<String, dynamic>.from(json))
            .toList(); // Flat Map
      } else {
        throw Exception('Erreur: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Debug bookings client: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  // ✅ Fix : Changé pour retourner List<Map<String, dynamic>> flat comme getBookingsByClient, pour cohérence et éviter nesting/erreurs de type
  static Future<List<Map<String, dynamic>>> getBookingsByWorker(
      String workerEmail) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final encoded = Uri.encodeComponent(workerEmail);
      final uri = Uri.parse('$baseUrl/bookings/worker/email/$encoded');
      final response = await http.get(uri, headers: headers);
      // ✅ Fix : Print safe pour éviter RangeError (substring seulement si longueur >= 500)
      final bodyPreview = response.body.length > 500
          ? response.body.substring(0, 500) + '...'
          : response.body;
      print(
          'Debug bookings worker: Status = ${response.statusCode}, Body = $bodyPreview');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => Map<String, dynamic>.from(json))
            .toList(); // Flat Map
      } else {
        throw Exception('Erreur: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Debug bookings worker: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, dynamic>> uploadProfileImage(
      String email, dynamic imageData) async {
    try {
      final token = await _getToken();
      if (token == null) return {'success': false, 'message': 'Reconnecte-toi'};
      final request = http.MultipartRequest(
          'POST', Uri.parse('$baseUrl/auth/upload-profile-image'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['email'] = email;
      if (kIsWeb) {
        if (imageData != null) {
          final bytes = imageData as Uint8List;
          request.files.add(http.MultipartFile.fromBytes('image', bytes,
              filename: 'profile.jpg'));
        }
      } else {
        if (imageData != null) {
          request.files.add(await http.MultipartFile.fromPath(
              'image', (imageData as File).path));
        }
      }
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      print(
          'Debug upload profile: Status = ${response.statusCode}, Body = $responseBody');
      if (response.statusCode == 200) {
        String path = responseBody;
        final idx = responseBody.indexOf('/uploads');
        if (idx != -1) {
          path = responseBody.substring(idx).trim();
        } else {
          path = responseBody.trim();
        }
        return {'success': true, 'message': 'Photo uploadée', 'path': path};
      } else {
        String message = 'Erreur upload: ${response.statusCode}';
        if (response.statusCode == 500 &&
            responseBody.contains('photo sauvée')) {
          message = 'Photo ajoutée (erreur serveur mineure)';
        }
        return {'success': false, 'message': message, 'body': responseBody};
      }
    } catch (e) {
      print('Debug upload profile: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> sendMessage(
      String senderId, String receiverId, String content) async {
    try {
      final token = await _getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final body = jsonEncode(
          {'senderId': senderId, 'receiverId': receiverId, 'content': content});
      final response = await http.post(
        Uri.parse('$baseUrl/messages/text'),
        headers: headers,
        body: body,
      );
      print(
          'Debug send message: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': 'Erreur envoi: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug send message: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> sendMessageWithImage(String senderId,
      String receiverId, String content, File imageFile) async {
    try {
      final token = await _getToken();
      if (token == null) return {'success': false, 'message': 'Reconnecte-toi'};
      final request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/messages'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['senderId'] = senderId;
      request.fields['receiverId'] = receiverId;
      request.fields['content'] = content.isEmpty ? '' : content;
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      print(
          'Debug send message with image: Status = ${response.statusCode}, Body = $responseBody');
      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': 'Erreur envoi photo: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug send message with image: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<List<MessageModel>> getConversation(
      String userId, String otherId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/messages/conversation/$userId/$otherId'),
        headers: headers,
      );
      print('Debug get conversation: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MessageModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug get conversation: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<List<MessageModel>> getUnreadMessages(String userId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/messages/unread/$userId'),
        headers: headers,
      );
      print('Debug get unread: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MessageModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug get unread: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> markAsRead(String messageId) async {
    try {
      final token = await _getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final response = await http.put(
        Uri.parse('$baseUrl/messages/$messageId/read'),
        headers: headers,
      );
      print('Debug mark read: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'message': data['success']};
      } else {
        return {
          'success': false,
          'message': 'Erreur mark read: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug mark read: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<List<Map<String, dynamic>>> getAllConversations(
      String userId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/messages/conversations/$userId'),
        headers: headers,
      );
      print(
          'Debug get all conversations: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Map<String, dynamic>.from(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug get all conversations: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> createPublication(
      String authorId, String content) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final body = jsonEncode({'authorId': authorId, 'content': content});
      final response = await http.post(
        Uri.parse('$baseUrl/publications'),
        headers: headers,
        body: body,
      );
      print(
          'Debug create publication: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'publication': data['publication']};
      } else {
        return {
          'success': false,
          'message': 'Erreur création: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug create publication: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> createPublicationWithImage(
      String authorId, String content, File? imageFile) async {
    try {
      final token = await _getToken();
      if (token == null) return {'success': false, 'message': 'Reconnecte-toi'};
      final request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/publications'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['authorId'] = authorId;
      request.fields['content'] = content;
      if (imageFile != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', imageFile.path));
      }
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      print(
          'Debug create publication with image: Status = ${response.statusCode}, Body = $responseBody');
      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        return {'success': true, 'publication': data['publication']};
      } else {
        return {
          'success': false,
          'message': 'Erreur création: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug create publication with image: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<List<PublicationModel>> getAllPublications() async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/publications'),
        headers: headers,
      );
      print('Debug get publications: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => PublicationModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug get publications: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> likePublication(
      String publicationId, String userId) async {
    try {
      final token = await _getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final response = await http.put(
        Uri.parse('$baseUrl/publications/$publicationId/like'),
        headers: headers,
        body: jsonEncode({'userId': userId}),
      );
      print('Debug like publication: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'publication': data['publication']};
      } else {
        throw Exception('Erreur like: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug like publication: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> addComment(
      String publicationId, String userId, String comment) async {
    try {
      final token = await _getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final body = jsonEncode({'userId': userId, 'comment': comment});
      final response = await http.post(
        Uri.parse('$baseUrl/publications/$publicationId/comment'),
        headers: headers,
        body: body,
      );
      print('Debug add comment: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'publication': data['publication']};
      } else {
        throw Exception('Erreur comment: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug add comment: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<List<CommentModel>> getComments(String publicationId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/publications/$publicationId/comments'),
        headers: headers,
      );
      print('Debug get comments: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => CommentModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Debug get comments: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<List<PublicationModel>> getPublicationsByType(
      String type) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/publications/type/$type'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => PublicationModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> postuler(
      String workerId, String publicationId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final body =
          jsonEncode({'workerId': workerId, 'publicationId': publicationId});
      final response = await http.post(
        Uri.parse('$baseUrl/applications'),
        headers: headers,
        body: body,
      );
      print(
          'Debug postuler: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'application': data['application']};
      } else {
        final errorBody = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorBody['message'] ?? 'Erreur: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug postuler: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, bool>> hasApplied(
      String workerId, String publicationId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/applications/check/$workerId/$publicationId'),
        headers: headers,
      );
      print(
          'Debug hasApplied: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'applied': data['applied'] ?? false};
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug hasApplied: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<Map<String, dynamic>> acceptBooking(String bookingId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.put(
        Uri.parse('$baseUrl/bookings/$bookingId/accept'),
        headers: headers,
      );
      print('Debug accept booking: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'booking': data['booking']};
      } else {
        return {
          'success': false,
          'message': 'Erreur accept: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug accept booking: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> rejectBooking(String bookingId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.put(
        Uri.parse('$baseUrl/bookings/$bookingId/reject'),
        headers: headers,
      );
      print('Debug reject booking: Status = ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'booking': data['booking']};
      } else {
        return {
          'success': false,
          'message': 'Erreur reject: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Debug reject booking: Erreur = $e');
      return {'success': false, 'message': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> addReview(
      String workerId, String clientId, int stars, String comment) async {
    try {
      final token = await _getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
      final body = jsonEncode({
        'workerId': workerId,
        'clientId': clientId,
        'stars': stars,
        'comment': comment,
      });
      final response = await http.post(
        Uri.parse('$baseUrl/workers/$workerId/reviews'),
        headers: headers,
        body: body,
      );
      print(
          'Debug add review: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'review': data['review']}; // Flat review
      } else {
        final errorBody = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Erreur serveur'};
        throw Exception(
            errorBody['message'] ?? 'Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug add review: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  static Future<List<ReviewModel>> getReviewsByWorker(String workerId) async {
    try {
      final token = await _getToken();
      final headers = {'Authorization': 'Bearer $token'};
      final response = await http.get(
        Uri.parse('$baseUrl/workers/$workerId/reviews'),
        headers: headers,
      );
      print(
          'Debug get reviews: Status = ${response.statusCode}, Body = ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('Debug get reviews: Erreur = $e');
      throw Exception('Erreur réseau: $e');
    }
  }
}
