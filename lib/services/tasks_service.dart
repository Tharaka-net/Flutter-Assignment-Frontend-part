
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import 'package:jwt_decoder/jwt_decoder.dart';


class TaskService {
  final String baseUrl = "http://10.0.2.2:8080/api/tasks";
  
   // static String? _token; // store token globally

  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  //fetched user name
  Future<String?> getUsername() async {
  String? token = await getToken();

  if (token != null && !JwtDecoder.isExpired(token)) {
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

    // 'username' key must match your backend token payload
    return decodedToken["username"];
  }
  return null;
}





  Future<List<Task>> getTasks() async {
    String? token = await getToken();
    var response = await http.get(Uri.parse(baseUrl), headers: {
      "Authorization": "Bearer $token",
    });
    List data = json.decode(response.body);
    return data.map((e) => Task.fromJson(e)).toList();
  }



  Future<Task> addTask(Task task) async {
    String? token = await getToken();
    var response = await http.post(Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json", "Authorization": "Bearer $token"},
      body: json.encode(task.toJson()),
    );
    return Task.fromJson(json.decode(response.body));
  }



/*
Future<Task> updateTask(int id, String title, String description) async {
  String? token = await getToken();
  var response = await http.put(
    Uri.parse("$baseUrl/$id"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: json.encode({
      "title": title,
      "description": description,
    }),
  );

  if (response.statusCode == 200) {
    return Task.fromJson(json.decode(response.body));
  } else {
    throw Exception("Failed to update task");
  }
}
*/


Future<Task> updateTaskdetails(int id, String title, String description, String status) async {
  String? token = await getToken(); // Get saved JWT token
  
  var response = await http.put(
    Uri.parse("$baseUrl/details/$id"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: json.encode({
      "title": title,
      "description": description,
      "status": status,
    }),
  );

  print("Update Response: ${response.statusCode}");
  print("Response Body: ${response.body}");

  if (response.statusCode == 200) {
    return Task.fromJson(json.decode(response.body));
  } else {
    throw Exception("Failed to update task");
  }
}




  Future<Task> updateTaskStatus(int id, String status) async {
    String? token = await getToken();
    var response = await http.put(Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json", "Authorization": "Bearer $token"},
      body: json.encode({"status": status}),
    );
    return Task.fromJson(json.decode(response.body));
  }


  Future<void> deleteTask(int id) async {
    String? token = await getToken();
    await http.delete(Uri.parse("$baseUrl/$id"),
      headers: {"Authorization": "Bearer $token"},
    );
  }
}
