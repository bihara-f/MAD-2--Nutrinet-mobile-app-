import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'auth_manager.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static const String registerUrl = '$baseUrl/auth/register';
  static const String loginUrl = '$baseUrl/auth/login';
  static const String profileUrl = '$baseUrl/user/profile';

  // Register
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String contactNumber,
    String username,
    String gender,
  ) async {
    try {
      print('API: Initiating user registration request for: $email');
      print('API: Registration endpoint: $registerUrl');

      final requestBody = {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'contact_number': contactNumber,
        'username': username,
        'gender': gender,
        'terms': true, // Accept terms and conditions
      };

      print('API: Request payload prepared for registration');

      final response = await http
          .post(
            Uri.parse(registerUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(Duration(seconds: 10));

      print('API: Registration response status: ${response.statusCode}');
      print('API: Registration response received');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final errorBody = jsonDecode(response.body);
        return {'message': errorBody['message'] ?? 'Registration failed'};
      }
    } catch (e) {
      print('API: Registration request failed - $e');
      return {
        'message':
            'Network error: Unable to connect to server. Please check your internet connection.',
      };
    }
  }

  // Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      print('API: Initiating authentication request for: $email');
      print('API: Authentication endpoint: $loginUrl');

      final response = await http
          .post(
            Uri.parse(loginUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(Duration(seconds: 10));

      print('API: Authentication response status: ${response.statusCode}');
      print('API: Authentication response received');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorBody = jsonDecode(response.body);
        return {'message': errorBody['message'] ?? 'Login failed'};
      }
    } catch (e) {
      print('API: Authentication request failed - $e');
      return {
        'message':
            'Network error: Unable to connect to server. Please check your internet connection.',
      };
    }
  }

  // Fetch Profile (protected)
  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse(profileUrl),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body);
  }

  // Legacy methods for backward compatibility
  static Future<List<Map<String, dynamic>>> getDietPlans() async {
    // Return offline data for now
    return [
      {
        'id': 1,
        'title': 'Weight Loss Plan',
        'description': 'A comprehensive 30-day weight loss diet plan',
        'duration': '30 days',
        'price': 'LKR 2500',
        'image': 'asset/diet-planner.jpg',
      },
      {
        'id': 2,
        'title': 'Muscle Gain Plan',
        'description': 'High protein diet plan for muscle building',
        'duration': '45 days',
        'price': 'LKR 3000',
        'image': 'asset/fittrain.jpeg',
      },
    ];
  }

  static Future<List<Map<String, dynamic>>> getPackages() async {
    // Return simple offline data with all 6 packages
    return [
      {
        'id': 1,
        'title': 'Diet Plan',
        'price': '700 LKR',
        'image': 'asset/diet-planner.jpg',
        'description':
            'Comprehensive diet planning with personalized nutritional guidance',
        'duration': '30 days',
      },
      {
        'id': 2,
        'title': 'Fitness Training',
        'price': '700 LKR',
        'image': 'asset/fittrain.jpeg',
        'description':
            'Professional fitness training sessions with certified trainers',
        'duration': '1 month',
      },
      {
        'id': 3,
        'title': 'Nutritional Guidelines',
        'price': '700 LKR',
        'image': 'asset/nutri.jpeg',
        'description': 'Expert nutritional advice and comprehensive guidelines',
        'duration': 'Ongoing',
      },
      {
        'id': 4,
        'title': 'Diet Plan + Fitness Training',
        'price': '1000 LKR',
        'image': 'asset/dietfit.webp',
        'description':
            'Perfect combination of personalized diet planning and professional fitness training',
        'duration': '6 weeks',
      },
      {
        'id': 5,
        'title': 'Nutritional Guidelines + Fitness Training',
        'price': '1200 LKR',
        'image': 'asset/nutri+fitness.png',
        'description':
            'Holistic health approach combining expert nutritional guidance with professional fitness training',
        'duration': '8 weeks',
      },
      {
        'id': 6,
        'title': 'All In One Package',
        'price': '1600 LKR',
        'image': 'asset/allinone.jpeg',
        'description':
            'The ultimate comprehensive health and wellness package combining all our services',
        'duration': '12 weeks',
        'badge': 'Most Popular',
      },
    ];
  }

  static Future<List<dynamic>> fetchPackages() async {
    final packages = await getPackages();
    return packages;
  }

  static Future<List<dynamic>> fetchDietPlans() async {
    final plans = await getDietPlans();
    return plans;
  }

  static Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasValidToken() async {
    final token = await AuthManager.getToken();
    return token != null && token.isNotEmpty;
  }
}
