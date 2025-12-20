import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_service.dart';
import 'branch_service.dart';

class InitializeDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final MenuService _menuService = MenuService();
  final BranchService _branchService = BranchService();

  // Initialize all data - call this once when app first runs
  Future<void> initializeAllData() async {
    try {
      print('🔄 Starting data initialization/update...');

      // Always run initialization to ensure all data is up to date
      await _menuService.initializeMenuData();

      // Initialize branches
      await _branchService.initializeBranches();

      print('✅ Data initialization/update completed successfully!');
    } catch (e) {
      print('❌ Error initializing data: $e');
      rethrow;
    }
  }

  // Force re-initialize (use with caution - deletes existing data)
  Future<void> forceReinitialize() async {
    try {
      print('⚠️ Force re-initializing data (deleting existing data)...');

      // Delete existing data
      await _deleteCollection('categories');
      await _deleteCollection('menuItems');
      await _deleteCollection('modifiers');
      await _deleteCollection('branches');

      print('🗑️ Existing data deleted');

      // Re-initialize
      await _menuService.initializeMenuData();
      await _branchService.initializeBranches();

      print('✅ Force re-initialization completed!');
    } catch (e) {
      print('❌ Error during force re-initialization: $e');
      rethrow;
    }
  }

  Future<void> _deleteCollection(String collectionName) async {
    final snapshot = await _firestore.collection(collectionName).get();
    final batch = _firestore.batch();

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}
