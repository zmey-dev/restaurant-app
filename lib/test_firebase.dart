import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseTestPage extends StatefulWidget {
  const FirebaseTestPage({super.key});

  @override
  State<FirebaseTestPage> createState() => _FirebaseTestPageState();
}

class _FirebaseTestPageState extends State<FirebaseTestPage> {
  final List<String> _logs = [];
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _runTests();
  }

  void _addLog(String message) {
    setState(() {
      _logs.add(message);
    });
    print(message);
  }

  Future<void> _runTests() async {
    _addLog('========== Firebase Test Started ==========');

    // Test 1: Firebase initialization
    try {
      _addLog('Test 1: Checking Firebase initialization...');
      final app = Firebase.app();
      _addLog('✅ Firebase is initialized: ${app.name}');
      _addLog('   Project ID: ${app.options.projectId}');
      _addLog('   App ID: ${app.options.appId}');
    } catch (e) {
      _addLog('❌ Firebase not initialized: $e');
      return;
    }

    // Test 2: Firebase Auth instance
    try {
      _addLog('\nTest 2: Checking Firebase Auth...');
      _addLog('✅ Firebase Auth instance created');
      _addLog('   Current user: ${_auth.currentUser?.email ?? "None"}');
    } catch (e) {
      _addLog('❌ Firebase Auth error: $e');
    }

    // Test 3: Firestore instance
    try {
      _addLog('\nTest 3: Checking Firestore...');
      _addLog('✅ Firestore instance created');
    } catch (e) {
      _addLog('❌ Firestore error: $e');
    }

    // Test 4: Internet connectivity test
    try {
      _addLog('\nTest 4: Testing internet connectivity...');
      await _firestore
          .collection('_test_connection')
          .doc('test')
          .set({'timestamp': FieldValue.serverTimestamp()});
      _addLog('✅ Firestore write successful (internet working)');
    } catch (e) {
      _addLog('❌ Firestore write failed: $e');
      _addLog('   This usually means:');
      _addLog('   - No internet connection');
      _addLog('   - Firestore not enabled in Firebase Console');
      _addLog('   - Firestore rules blocking access');
    }

    // Test 5: Try to create a test user
    try {
      _addLog('\nTest 5: Testing user registration...');
      final testEmail = 'test${DateTime.now().millisecondsSinceEpoch}@test.com';
      final testPassword = 'test123456';

      _addLog('   Creating user: $testEmail');
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: testEmail,
        password: testPassword,
      );

      _addLog('✅ User created successfully');
      _addLog('   UID: ${result.user?.uid}');
      _addLog('   Email: ${result.user?.email}');

      // Clean up
      _addLog('   Cleaning up test user...');
      await result.user?.delete();
      _addLog('   Test user deleted');
    } on FirebaseAuthException catch (e) {
      _addLog('❌ Firebase Auth error:');
      _addLog('   Code: ${e.code}');
      _addLog('   Message: ${e.message}');

      if (e.code == 'operation-not-allowed') {
        _addLog('   ⚠️  Email/Password authentication is NOT ENABLED!');
        _addLog('   Go to Firebase Console → Authentication → Sign-in method');
        _addLog('   Enable Email/Password provider');
      }
    } catch (e) {
      _addLog('❌ Unexpected error: $e');
    }

    _addLog('\n========== Firebase Test Completed ==========');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Test'),
        backgroundColor: const Color(0xFF5E8A75),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _logs.clear();
                        });
                        _runTests();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5E8A75),
                      ),
                      child: const Text(
                        'Run Tests Again',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  Color textColor = Colors.black87;

                  if (log.contains('✅')) {
                    textColor = Colors.green;
                  } else if (log.contains('❌')) {
                    textColor = Colors.red;
                  } else if (log.contains('⚠️')) {
                    textColor = Colors.orange;
                  } else if (log.contains('Test')) {
                    textColor = const Color(0xFF2B475C);
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      log,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: textColor,
                        fontWeight: log.contains('Test') ||
                                log.contains('===')
                            ? FontWeight.bold
                            : FontWeight.normal,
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
}
