import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CheckFirestoreDataPage extends StatefulWidget {
  const CheckFirestoreDataPage({super.key});

  @override
  State<CheckFirestoreDataPage> createState() => _CheckFirestoreDataPageState();
}

class _CheckFirestoreDataPageState extends State<CheckFirestoreDataPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Get all users from Firestore
      final querySnapshot = await _firestore.collection('users').get();

      setState(() {
        _users = querySnapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data(),
          };
        }).toList();
        _isLoading = false;
      });

      print('✅ Found ${_users.length} users in Firestore');
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
      print('❌ Error loading users: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Firestore Data'),
        backgroundColor: const Color(0xFF5E8A75),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Current User Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF6F6F6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current User (Firebase Auth):',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2B475C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentUser != null
                        ? 'Email: ${currentUser.email}\nUID: ${currentUser.uid}'
                        : 'No user logged in',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4E4D4D),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Users List Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Users in Firestore: ${_users.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2B475C),
                    ),
                  ),
                  if (_users.isEmpty && !_isLoading)
                    const Text(
                      'No data found',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                ],
              ),
            ),
            // Loading or Error or List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF5E8A75),
                      ),
                    )
                  : _errorMessage.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 48,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Error loading data:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _errorMessage,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4E4D4D),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _loadUsers,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF5E8A75),
                                  ),
                                  child: const Text(
                                    'Retry',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _users.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.person_off,
                                    color: Color(0xFF9D9D9D),
                                    size: 48,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No users registered yet',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF4E4D4D),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Register a new user to see data here',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9D9D9D),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _users.length,
                              itemBuilder: (context, index) {
                                final user = _users[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.person,
                                              color: Color(0xFF5E8A75),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${user['name']} ${user['lastName']}',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF2B475C),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        _buildInfoRow(
                                            Icons.email, user['email']),
                                        _buildInfoRow(
                                            Icons.phone, user['phone']),
                                        _buildInfoRow(Icons.cake,
                                            user['birthday'] ?? 'N/A'),
                                        _buildInfoRow(Icons.person_outline,
                                            user['gender'] ?? 'N/A'),
                                        const Divider(height: 16),
                                        Text(
                                          'UID: ${user['id']}',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF9D9D9D),
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String? text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFF9D9D9D),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text ?? 'N/A',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4E4D4D),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
