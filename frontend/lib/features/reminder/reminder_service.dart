import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'reminder_model.dart';

class ReminderService {
  static const Duration timeoutDuration = Duration(seconds: 10);

  // Dynamic baseUrl depending on Platform
  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost:5000/api/reminders";
    } else if (Platform.isAndroid) {
      // 10.0.2.2 points to host localhost in Android Emulator
      return "http://10.0.2.2:5000/api/reminders";
    } else {
      return "http://localhost:5000/api/reminders";
    }
  }

  // Get all reminders
  static Future<List<Reminder>> getReminders() async {
    try {
      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        final List<dynamic> body = json.decode(response.body);
        return body.map((item) => Reminder.fromJson(item)).toList();
      } else {
        final errorMsg = _extractErrorMessage(response.body, "Failed to load reminders");
        throw Exception(errorMsg);
      }
    } on TimeoutException {
      throw Exception("Connection timed out. Please check your network and backend server.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Error connecting to server: $e");
    }
  }

  // Create new reminder
  static Future<Reminder> createReminder({
    required String name,
    required double amount,
    required String type,
    required DateTime dueDate,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: {"Content-Type": "application/json"},
            body: json.encode({
              "name": name,
              "amount": amount,
              "type": type,
              "dueDate": dueDate.toIso8601String(),
            }),
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 201) {
        return Reminder.fromJson(json.decode(response.body));
      } else {
        final errorMsg = _extractErrorMessage(response.body, "Failed to create reminder");
        throw Exception(errorMsg);
      }
    } on TimeoutException {
      throw Exception("Connection timed out while creating reminder.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Error connecting to server: $e");
    }
  }

  // Update existing reminder
  static Future<Reminder> updateReminder({
    required String id,
    String? name,
    double? amount,
    String? type,
    DateTime? dueDate,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (amount != null) data['amount'] = amount;
      if (type != null) data['type'] = type;
      if (dueDate != null) data['dueDate'] = dueDate.toIso8601String();

      final response = await http
          .put(
            Uri.parse("$baseUrl/$id"),
            headers: {"Content-Type": "application/json"},
            body: json.encode(data),
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return Reminder.fromJson(json.decode(response.body));
      } else {
        final errorMsg = _extractErrorMessage(response.body, "Failed to update reminder");
        throw Exception(errorMsg);
      }
    } on TimeoutException {
      throw Exception("Connection timed out while updating reminder.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Error connecting to server: $e");
    }
  }

  // Delete a reminder
  static Future<void> deleteReminder(String id) async {
    try {
      final response = await http
          .delete(Uri.parse("$baseUrl/$id"))
          .timeout(timeoutDuration);

      if (response.statusCode != 200) {
        final errorMsg = _extractErrorMessage(response.body, "Failed to delete reminder");
        throw Exception(errorMsg);
      }
    } on TimeoutException {
      throw Exception("Connection timed out while deleting reminder.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Error connecting to server: $e");
    }
  }

  static String _extractErrorMessage(String responseBody, String defaultMsg) {
    try {
      final parsed = json.decode(responseBody);
      if (parsed is Map && parsed['message'] != null) {
        return parsed['message'].toString();
      }
    } catch (_) {}
    return defaultMsg;
  }
}

