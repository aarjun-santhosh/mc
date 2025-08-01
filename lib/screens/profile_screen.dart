import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storage = const FlutterSecureStorage();
  String? name;
  String? email;
  String? profileImageUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
  }

  Future<void> _fetchUserDetails() async {
    try {
      final token = await _storage.read(key: 'token');
      final userID = await _storage.read(key: 'userID');
      print('Token: $token');
      print('UserID: $userID');

      if (token == null || userID == null) {
        print('Missing token or userID');
        _logout();
        return;
      }

      final url = Uri.parse('https://www.viknbooks.com/api/v10/users/user-view/${userID.toString().replaceAll(RegExp(r'[^0-9a-zA-Z\-]'), '')}');

      print('Fetching from: $url');

      final response = await http
          .get(url, headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          })
          .timeout(const Duration(seconds: 10));

      print('Response Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {

          name = data['username'] ?? 'No name';
          email = data['email'] ?? 'No email';
          profileImageUrl = data['profile_image'];
          _isLoading = false;
        });
      } else if (response.statusCode == 401 || response.statusCode == 403) {
      
        _logout();
      } else {
        _showError('Failed to load user details. Please try again later.');
      }
    } on http.ClientException catch (e) {
      print('ClientException: $e');
      _showError('Network error: Failed to fetch user details.');
    } catch (e) {
      print('Error fetching user: $e');
      _showError('An unexpected error occurred.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    await _storage.deleteAll();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 20),
                    margin: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 30),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 18, 18, 18),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 100,
                              width: 100,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: profileImageUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.network(profileImageUrl!,
                                          fit: BoxFit.cover))
                                  : Image.asset(
                                      'assets/images/pngaaa 1.png',
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name ?? '',
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                Text(email ?? '',
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.blue)),
                              ],
                            ),
                            const Spacer(),
                            const Icon(Icons.edit_square,
                                color: Colors.white, size: 40),
                          ],
                        ),
                        const SizedBox(height: 20),
                
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _logout,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 20),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.logout_outlined,
                                    size: 30, color: Colors.red),
                                SizedBox(width: 10),
                                Text('Logout',
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 25,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
