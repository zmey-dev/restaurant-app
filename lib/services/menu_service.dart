import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_category_model.dart';
import '../models/menu_item_model.dart';
import '../models/modifier_model.dart';

class MenuService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final MenuService _instance = MenuService._internal();
  factory MenuService() => _instance;
  MenuService._internal();

  // Categories operations
  Future<List<MenuCategory>> getCategories() async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .orderBy('sortOrder')
          .get();

      return snapshot.docs
          .map((doc) => MenuCategory.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting categories: $e');
      rethrow;
    }
  }

  Stream<List<MenuCategory>> getCategoriesStream() {
    return _firestore
        .collection('categories')
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuCategory.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    });
  }

  // Menu items operations
  Future<List<MenuItem>> getMenuItemsByCategory(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection('menuItems')
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('sortOrder')
          .get();

      return snapshot.docs
          .map((doc) => MenuItem.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting menu items: $e');
      rethrow;
    }
  }

  Future<MenuItem?> getMenuItemById(String menuItemId) async {
    try {
      final doc = await _firestore.collection('menuItems').doc(menuItemId).get();

      if (doc.exists) {
        return MenuItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      print('Error getting menu item: $e');
      rethrow;
    }
  }

  // Modifiers operations
  Future<List<Modifier>> getModifiersByType(String modifierType) async {
    try {
      final snapshot = await _firestore
          .collection('modifiers')
          .where('modifierType', isEqualTo: modifierType)
          .orderBy('sortOrder')
          .get();

      return snapshot.docs
          .map((doc) => Modifier.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting modifiers: $e');
      rethrow;
    }
  }

  Future<Map<String, List<Modifier>>> getAllModifiers() async {
    try {
      final snapshot = await _firestore
          .collection('modifiers')
          .orderBy('sortOrder')
          .get();

      final allModifiers = snapshot.docs
          .map((doc) => Modifier.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();

      // Group by modifier type
      final Map<String, List<Modifier>> groupedModifiers = {};
      for (var modifier in allModifiers) {
        if (!groupedModifiers.containsKey(modifier.modifierType)) {
          groupedModifiers[modifier.modifierType] = [];
        }
        groupedModifiers[modifier.modifierType]!.add(modifier);
      }

      return groupedModifiers;
    } catch (e) {
      print('Error getting all modifiers: $e');
      rethrow;
    }
  }

  // Initialize menu data (for first-time setup or updates)
  Future<void> initializeMenuData() async {
    try {
      print('🔄 Starting menu data initialization/update...');

      // Always update/add categories
      final categories = _getInitialCategories();
      for (var category in categories) {
        await _firestore.collection('categories').doc(category.id).set(
          category.toMap(),
          SetOptions(merge: true), // Merge with existing data
        );
      }
      print('✅ Categories updated: ${categories.length}');

      // Always update/add menu items
      final menuItems = _getInitialMenuItems();
      for (var item in menuItems) {
        await _firestore.collection('menuItems').doc(item.id).set(
          item.toMap(),
          SetOptions(merge: true), // Merge with existing data
        );
      }
      print('✅ Menu items updated: ${menuItems.length}');

      // Always update/add modifiers
      final modifiers = _getInitialModifiers();
      for (var modifier in modifiers) {
        await _firestore.collection('modifiers').doc(modifier.id).set(
          modifier.toMap(),
          SetOptions(merge: true), // Merge with existing data
        );
      }
      print('✅ Modifiers updated: ${modifiers.length}');

      print('✅ Menu data initialized/updated successfully!');
    } catch (e) {
      print('❌ Error initializing menu data: $e');
      rethrow;
    }
  }

  // Get initial categories data
  List<MenuCategory> _getInitialCategories() {
    return [
      MenuCategory(id: 'tacos', name: 'Tacos', imagePath: 'assets/Categories Pics/tacos.png', sortOrder: 1),
      MenuCategory(id: 'burrito', name: 'Burrito', imagePath: 'assets/Categories Pics/burrito.png', sortOrder: 2),
      MenuCategory(id: 'quesadillas', name: 'Quesadillas', imagePath: 'assets/Categories Pics/quesadillas.png', sortOrder: 3),
      MenuCategory(id: 'bowls', name: 'Bowls', imagePath: 'assets/Categories Pics/bowls.png', sortOrder: 4),
      MenuCategory(id: 'nachos', name: 'Nachos', imagePath: 'assets/Categories Pics/nachos.png', sortOrder: 5),
      MenuCategory(id: 'salads', name: 'Salads', imagePath: 'assets/Categories Pics/salads.png', sortOrder: 6),
      MenuCategory(id: 'sides', name: 'Sides', imagePath: 'assets/Categories Pics/sides.png', sortOrder: 7),
      MenuCategory(id: 'drinks', name: 'Drinks', imagePath: 'assets/Categories Pics/drinks.png', sortOrder: 8),
      MenuCategory(id: 'birria', name: 'Birria', imagePath: 'assets/Categories Pics/birria.png', sortOrder: 9),
      MenuCategory(id: 'party_packs', name: 'Party Packs', imagePath: 'assets/Categories Pics/party_packs.png', sortOrder: 10),
    ];
  }

  // Get initial menu items data
  List<MenuItem> _getInitialMenuItems() {
    return [
      MenuItem(
        id: 'burrito_grilled_chicken',
        name: 'Burrito Grilled chicken',
        description: 'Tu burrito, tus reglas. Combínalo como quieras... y no olvides el Guac!',
        basePrice: 13.06,
        imagePath: 'assets/shop/11.png',
        categoryId: 'burrito',
        prepTime: 15,
        isFeatured: true,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'tacos_grilled_chicken',
        name: 'Tacos Grilled chicken',
        description: 'Deliciosos tacos con pollo a la parrilla y tus ingredientes favoritos.',
        basePrice: 10.99,
        imagePath: 'assets/Categories Pics/tacos.png',
        categoryId: 'tacos',
        prepTime: 12,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'quesadilla_grilled_chicken',
        name: 'Quesadilla Grilled chicken',
        description: 'Quesadilla con queso derretido y pollo a la parrilla.',
        basePrice: 11.99,
        imagePath: 'assets/Categories Pics/quesadillas.png',
        categoryId: 'quesadillas',
        prepTime: 15,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'bowl_grilled_chicken',
        name: 'Bowl Grilled chicken',
        description: 'Bowl saludable con arroz, frijoles, y tus ingredientes favoritos.',
        basePrice: 12.99,
        imagePath: 'assets/Categories Pics/bowls.png',
        categoryId: 'bowls',
        prepTime: 15,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'nachos_supreme',
        name: 'Nachos Supreme',
        description: 'Nachos crujientes con queso derretido y tus ingredientes favoritos.',
        basePrice: 9.99,
        imagePath: 'assets/Categories Pics/nachos.png',
        categoryId: 'nachos',
        prepTime: 10,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'salad_grilled_chicken',
        name: 'Salad Grilled chicken',
        description: 'Ensalada fresca con pollo a la parrilla y vegetales.',
        basePrice: 11.49,
        imagePath: 'assets/Categories Pics/salads.png',
        categoryId: 'salads',
        prepTime: 12,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'chips_and_guac',
        name: 'Chips & Guacamole',
        description: 'Chips crujientes con guacamole fresco hecho en casa.',
        basePrice: 5.99,
        imagePath: 'assets/Categories Pics/sides.png',
        categoryId: 'sides',
        prepTime: 5,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'horchata',
        name: 'Horchata',
        description: 'Refrescante bebida de arroz con canela.',
        basePrice: 3.99,
        imagePath: 'assets/Categories Pics/drinks.png',
        categoryId: 'drinks',
        prepTime: 2,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'birria_tacos',
        name: 'Birria Tacos',
        description: 'Tacos de birria con consomé para disfrutar.',
        basePrice: 14.99,
        imagePath: 'assets/Categories Pics/birria.png',
        categoryId: 'birria',
        prepTime: 20,
        isFeatured: false,
        sortOrder: 1,
      ),
      MenuItem(
        id: 'party_pack_tacos',
        name: 'Party Pack Tacos',
        description: 'Paquete de tacos para toda la familia.',
        basePrice: 49.99,
        imagePath: 'assets/Categories Pics/party_packs.png',
        categoryId: 'party_packs',
        prepTime: 30,
        isFeatured: false,
        sortOrder: 1,
      ),
    ];
  }

  // Get initial modifiers data
  List<Modifier> _getInitialModifiers() {
    return [
      // Proteínas
      Modifier(id: 'carne_asada', name: 'Carne asada', imagePath: 'assets/Modifiers Pics/proteinas/carne_asada.png', price: 8.99, modifierType: 'proteinas', sortOrder: 1),
      Modifier(id: 'grilled_chicken', name: 'Grilled chicken', imagePath: 'assets/Modifiers Pics/proteinas/grilled_chicken.png', price: 6.99, modifierType: 'proteinas', sortOrder: 2),
      Modifier(id: 'beef_barbacoa', name: 'Beef barbacoa', imagePath: 'assets/Modifiers Pics/proteinas/beef_barbacoa.png', price: 8.99, modifierType: 'proteinas', sortOrder: 3),
      Modifier(id: 'char_pastor', name: 'Char-grilled pastor', imagePath: 'assets/Modifiers Pics/proteinas/char_pastor.png', price: 6.99, modifierType: 'proteinas', sortOrder: 4),
      Modifier(id: 'veggie_choice', name: 'Vegetarian', imagePath: 'assets/Modifiers Pics/proteinas/veggie_choice.png', price: 6.99, modifierType: 'proteinas', sortOrder: 5),
      Modifier(id: 'birria_side', name: 'Birria', imagePath: 'assets/Modifiers Pics/proteinas/birria_side.png', price: 9.99, modifierType: 'proteinas', sortOrder: 6),
      Modifier(id: 'brisket_side', name: 'Brisket', imagePath: 'assets/Modifiers Pics/proteinas/brisket_side.png', price: 9.99, modifierType: 'proteinas', sortOrder: 7),
      Modifier(id: 'lengua_barbacoa', name: 'Lengua barbacoa', imagePath: 'assets/Modifiers Pics/proteinas/lengua_barbacoa.png', price: 10.99, modifierType: 'proteinas', sortOrder: 8),
      Modifier(id: 'shrimp_side', name: 'Shrimp', imagePath: 'assets/Modifiers Pics/proteinas/shrimp_side.png', price: 8.99, modifierType: 'proteinas', sortOrder: 9),
      Modifier(id: 'tampico_shrimp', name: 'Tampico shrimp', imagePath: 'assets/Modifiers Pics/proteinas/tampico_shrimp.png', price: 9.99, modifierType: 'proteinas', sortOrder: 10),

      // Proteínas extras
      Modifier(id: 'extra_carne_asada', name: 'Extra Carne asada', imagePath: 'assets/Modifiers Pics/proteinas/carne_asada.png', price: 3.00, modifierType: 'proteinas_extras', sortOrder: 1),
      Modifier(id: 'extra_grilled_chicken', name: 'Extra Grilled chicken', imagePath: 'assets/Modifiers Pics/proteinas/grilled_chicken.png', price: 2.49, modifierType: 'proteinas_extras', sortOrder: 2),
      Modifier(id: 'extra_beef_barbacoa', name: 'Extra Beef barbacoa', imagePath: 'assets/Modifiers Pics/proteinas/beef_barbacoa.png', price: 3.49, modifierType: 'proteinas_extras', sortOrder: 3),
      Modifier(id: 'extra_char_pastor', name: 'Extra Char-grilled pastor', imagePath: 'assets/Modifiers Pics/proteinas/char_pastor.png', price: 2.49, modifierType: 'proteinas_extras', sortOrder: 4),
      Modifier(id: 'extra_birria_meat', name: 'Extra Birria meat', imagePath: 'assets/Modifiers Pics/proteinas extras/extra_birria_meat.png', price: 3.99, modifierType: 'proteinas_extras', sortOrder: 5),

      // Arroz
      Modifier(id: 'cilantro_limon_rice', name: 'Cilantro limón', imagePath: 'assets/Modifiers Pics/arroz/rice_24oz.png', price: 0.0, modifierType: 'arroz', sortOrder: 1),
      Modifier(id: 'homemade_rice', name: 'Casero con vegetales', imagePath: 'assets/Modifiers Pics/arroz/homemade_rice.png', price: 0.0, modifierType: 'arroz', sortOrder: 2),
      Modifier(id: 'no_rice', name: 'No arroz', imagePath: 'assets/Modifiers Pics/arroz/no_rice.png', price: 0.0, modifierType: 'arroz', sortOrder: 3),

      // Frijoles
      Modifier(id: 'refried_beans', name: 'Refritos', imagePath: 'assets/Modifiers Pics/frijoles/refried_beans.png', price: 0.0, modifierType: 'frijoles', sortOrder: 1),
      Modifier(id: 'red_beans', name: 'Rojos guisados', imagePath: 'assets/Modifiers Pics/frijoles/red_beans.png', price: 0.0, modifierType: 'frijoles', sortOrder: 2),
      Modifier(id: 'black_beans', name: 'Negros', imagePath: 'assets/Modifiers Pics/frijoles/black_beans.png', price: 0.0, modifierType: 'frijoles', sortOrder: 3),
      Modifier(id: 'no_beans', name: 'No frijoles', imagePath: 'assets/Modifiers Pics/frijoles/no_beans.png', price: 0.0, modifierType: 'frijoles', sortOrder: 4),

      // Vegetales
      Modifier(id: 'veg_peppers', name: 'Salteados', imagePath: 'assets/Modifiers Pics/vegetales/veg_peppers.png', price: 0.0, modifierType: 'vegetales', sortOrder: 1),
      Modifier(id: 'veg_lettuce', name: 'Lechuga', imagePath: 'assets/Modifiers Pics/vegetales/veg_lettuce.png', price: 0.0, modifierType: 'vegetales', sortOrder: 2),
      Modifier(id: 'veg_tomato', name: 'Tomate', imagePath: 'assets/Modifiers Pics/vegetales/veg_tomato.png', price: 0.0, modifierType: 'vegetales', sortOrder: 3),
      Modifier(id: 'veg_red_onions', name: 'Cebolla roja', imagePath: 'assets/Modifiers Pics/vegetales/veg_red_onions.png', price: 0.0, modifierType: 'vegetales', sortOrder: 4),
      Modifier(id: 'veg_cilantro', name: 'Cilantro', imagePath: 'assets/Modifiers Pics/vegetales/veg_cilantro.png', price: 0.0, modifierType: 'vegetales', sortOrder: 5),
      Modifier(id: 'veg_corn', name: 'Maíz asado', imagePath: 'assets/Modifiers Pics/vegetales/veg_corn.png', price: 0.0, modifierType: 'vegetales', sortOrder: 6),
      Modifier(id: 'veg_jalapeno', name: 'Jalapeños', imagePath: 'assets/Modifiers Pics/vegetales/veg_jalapeno.png', price: 0.0, modifierType: 'vegetales', sortOrder: 7),
      Modifier(id: 'veg_limon', name: 'Limón', imagePath: 'assets/Modifiers Pics/vegetales/veg_limon.png', price: 0.0, modifierType: 'vegetales', sortOrder: 8),

      // Salsas
      Modifier(id: 'salsa_fuego', name: 'Salsa fuego', imagePath: 'assets/Modifiers Pics/salsas/salsa_fuego.png', price: 0.0, modifierType: 'salsas', sortOrder: 1),
      Modifier(id: 'salsa_chipotle', name: 'Chipotle', imagePath: 'assets/Modifiers Pics/salsas/salsa_chipotle.png', price: 0.0, modifierType: 'salsas', sortOrder: 2),
      Modifier(id: 'cilantro_ranch_dressing', name: 'Cilantro ranch', imagePath: 'assets/Modifiers Pics/salsas/cilantro_ranch_dressing.png', price: 0.0, modifierType: 'salsas', sortOrder: 3),
      Modifier(id: 'avocado_ranch_dressing', name: 'Avocado ranch', imagePath: 'assets/Modifiers Pics/salsas/avocado_ranch_dressing.png', price: 0.0, modifierType: 'salsas', sortOrder: 4),
      Modifier(id: 'creamy_salsa_dressing', name: 'Creamy salsa', imagePath: 'assets/Modifiers Pics/salsas/creamy_salsa_dressing.png', price: 0.0, modifierType: 'salsas', sortOrder: 5),
      Modifier(id: 'no_dressing', name: 'Sin salsa', imagePath: 'assets/Modifiers Pics/salsas/no_dressing.png', price: 0.0, modifierType: 'salsas', sortOrder: 6),
    ];
  }
}
