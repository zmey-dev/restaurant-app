import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/branch_model.dart';

class BranchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final BranchService _instance = BranchService._internal();
  factory BranchService() => _instance;
  BranchService._internal();

  // Get all active branches
  Stream<List<Branch>> getBranches() {
    return _firestore
        .collection('branches')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Branch.fromJson(data);
      }).toList();
    });
  }

  // Get branch by ID
  Future<Branch?> getBranchById(String branchId) async {
    try {
      final doc = await _firestore.collection('branches').doc(branchId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return Branch.fromJson(data);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting branch: $e');
      return null;
    }
  }

  // Initialize branches in Firestore (run once)
  Future<void> initializeBranches() async {
    try {
      // Check if branches already exist
      final snapshot = await _firestore.collection('branches').limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        debugPrint('Branches already initialized');
        return;
      }

      // Add default branches
      final defaultBranches = Branch.getDefaultBranches();
      final batch = _firestore.batch();

      for (var branch in defaultBranches) {
        final docRef = _firestore.collection('branches').doc(branch.id);
        batch.set(docRef, branch.toJson());
      }

      await batch.commit();
      debugPrint('Branches initialized successfully');
    } catch (e) {
      debugPrint('Error initializing branches: $e');
    }
  }

  // Add a new branch (admin function)
  Future<String?> addBranch(Branch branch) async {
    try {
      final docRef = await _firestore.collection('branches').add(branch.toJson());
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding branch: $e');
      return null;
    }
  }

  // Update a branch (admin function)
  Future<bool> updateBranch(String branchId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('branches').doc(branchId).update(data);
      return true;
    } catch (e) {
      debugPrint('Error updating branch: $e');
      return false;
    }
  }

  // Delete a branch (admin function)
  Future<bool> deleteBranch(String branchId) async {
    try {
      await _firestore.collection('branches').doc(branchId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting branch: $e');
      return false;
    }
  }

  // Get open branches only
  Stream<List<Branch>> getOpenBranches() {
    return getBranches().map((branches) {
      return branches.where((branch) => branch.isOpen()).toList();
    });
  }
}

// Helper function for debug printing
void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
