import 'package:http/http.dart' as http;
import 'dart:convert';

Future<String> fetchUserToken(String userId) async {
  final response = await http.get(Uri.parse('https://us-central1-contxtback.cloudfunctions.net/generateToken?userId=$userId'));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return data['token'];
  } else {
    throw Exception('Failed to load token');
  }
}
