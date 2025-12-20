import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reward_model.dart';

class RewardsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final RewardsService _instance = RewardsService._internal();
  factory RewardsService() => _instance;
  RewardsService._internal();

  // Get all active rewards
  Stream<List<Reward>> getRewards() {
    return _firestore
        .collection('rewards')
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Reward.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get all rewards (including inactive) for admin
  Stream<List<Reward>> getAllRewards() {
    return _firestore
        .collection('rewards')
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Reward.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get reward by ID
  Future<Reward?> getRewardById(String rewardId) async {
    try {
      final doc = await _firestore.collection('rewards').doc(rewardId).get();
      if (doc.exists) {
        return Reward.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting reward: $e');
      return null;
    }
  }

  // Initialize rewards in Firestore (run once)
  Future<void> initializeRewards() async {
    try {
      // Check if rewards already exist
      final snapshot = await _firestore.collection('rewards').limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        debugPrint('Rewards already initialized');
        return;
      }

      // Add default rewards
      final defaultRewards = Reward.getDefaultRewards();
      final batch = _firestore.batch();

      for (var reward in defaultRewards) {
        final docRef = _firestore.collection('rewards').doc(reward.id);
        batch.set(docRef, reward.toMap());
      }

      await batch.commit();
      debugPrint('Rewards initialized successfully');
    } catch (e) {
      debugPrint('Error initializing rewards: $e');
    }
  }

  // Add a new reward (admin function)
  Future<String?> addReward(Reward reward) async {
    try {
      final docRef = await _firestore.collection('rewards').add(reward.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding reward: $e');
      return null;
    }
  }

  // Update a reward (admin function)
  Future<bool> updateReward(String rewardId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('rewards').doc(rewardId).update(data);
      return true;
    } catch (e) {
      debugPrint('Error updating reward: $e');
      return false;
    }
  }

  // Delete a reward (admin function)
  Future<bool> deleteReward(String rewardId) async {
    try {
      await _firestore.collection('rewards').doc(rewardId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting reward: $e');
      return false;
    }
  }

  // Toggle reward active status (admin function)
  Future<bool> toggleRewardStatus(String rewardId, bool isActive) async {
    try {
      await _firestore.collection('rewards').doc(rewardId).update({
        'isActive': isActive,
      });
      return true;
    } catch (e) {
      debugPrint('Error toggling reward status: $e');
      return false;
    }
  }
}

// Helper function for debug printing
void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
