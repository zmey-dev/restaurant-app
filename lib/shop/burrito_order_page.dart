import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import 'widgets/food_section_widget.dart';
import '../home/home_page.dart';
import '../utils/responsive_utils.dart';
import '../services/menu_service.dart';
import '../services/cart_service.dart';
import '../services/auth_service.dart';
import '../models/modifier_model.dart';
import '../models/order_item_model.dart';
import '../models/menu_item_model.dart';

class BurritoOrderPage extends StatefulWidget {
  final String? categoryId;
  final String? categoryName;
  final String? categoryImagePath;
  final OrderItem? editingOrderItem; // For editing existing cart item

  const BurritoOrderPage({
    super.key,
    this.categoryId,
    this.categoryName,
    this.categoryImagePath,
    this.editingOrderItem,
  });

  @override
  State<BurritoOrderPage> createState() => _BurritoOrderPageState();
}

class _BurritoOrderPageState extends State<BurritoOrderPage> {
  final MenuService _menuService = MenuService();
  final CartService _cartService = CartService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  MenuItem? _menuItem;

  // Modifiers by type
  List<ModifierWithSelection> proteinas = [];
  List<ModifierWithSelection> proteinasExtras = [];
  List<ModifierWithSelection> arroz = [];
  List<ModifierWithSelection> frijoles = [];
  List<ModifierWithSelection> vegetales = [];
  List<ModifierWithSelection> salsas = [];
  List<FoodItem> extras = [];
  List<FoodItem> bebidas = [];
  List<FoodItem> hazloCombo = [];

  double basePrice = 0.0;
  double totalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    print('🚀 START: Loading data for category: ${widget.categoryId}');

    try {
      // Load menu item based on category
      MenuItem? menuItem;

      if (widget.categoryId != null) {
        try {
          final menuItems = await _menuService.getMenuItemsByCategory(widget.categoryId!);
          print('📋 Found ${menuItems.length} menu items for category ${widget.categoryId}');
          if (menuItems.isNotEmpty) {
            menuItem = menuItems.first;
            print('✅ Using menu item: ${menuItem.name}, image: ${menuItem.imagePath}');
          } else {
            print('⚠️ No menu items found for category ${widget.categoryId}, will use category image');
          }
        } catch (e) {
          print('⚠️ Error getting menu items by category: $e');
        }
      }

      // Don't fallback to burrito - let it use category image instead
      if (menuItem == null) {
        print('ℹ️ No specific menu item found, will use category image: ${widget.categoryImagePath}');
      }

      // Load all modifiers
      print('🔧 Attempting to load modifiers...');
      final modifiersMap = await _menuService.getAllModifiers();
      print('🔧 Loaded modifiers map with keys: ${modifiersMap.keys.toList()}');

      modifiersMap.forEach((key, value) {
        print('   - $key: ${value.length} items');
      });

      if (!mounted) {
        print('⚠️ Widget not mounted, returning');
        return;
      }

      print('📦 Setting state with loaded data...');
      setState(() {
        _menuItem = menuItem;
        basePrice = menuItem?.basePrice ?? 0.0;
        print('   Base price set to: $basePrice');
        print('   Menu item image: ${menuItem?.imagePath}');
        print('   Category image: ${widget.categoryImagePath}');
        print('   Will display: ${menuItem?.imagePath ?? widget.categoryImagePath ?? 'assets/shop/11.png'}');

        // Convert modifiers to ModifierWithSelection
        proteinas = (modifiersMap['proteinas'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Proteinas list created with ${proteinas.length} items');

        proteinasExtras = (modifiersMap['proteinas_extras'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Proteinas extras list created with ${proteinasExtras.length} items');

        arroz = (modifiersMap['arroz'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Arroz list created with ${arroz.length} items');

        frijoles = (modifiersMap['frijoles'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Frijoles list created with ${frijoles.length} items');

        vegetales = (modifiersMap['vegetales'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Vegetales list created with ${vegetales.length} items');

        salsas = (modifiersMap['salsas'] ?? [])
            .map((m) => ModifierWithSelection(m))
            .toList();
        print('   Salsas list created with ${salsas.length} items');

        // Set selections - either from editing item or defaults
        if (widget.editingOrderItem != null) {
          // Pre-select modifiers from the item being edited
          _preselectModifiersFromOrderItem(widget.editingOrderItem!);
          print('   Pre-selected modifiers from editing item');
        } else {
          // Set default selections for new items
          if (proteinas.isNotEmpty) {
            proteinas[0].isSelected = true;
            print('   Default proteina selected: ${proteinas[0].modifier.name}');
          }
          if (arroz.isNotEmpty) {
            arroz[0].isSelected = true;
            print('   Default arroz selected: ${arroz[0].modifier.name}');
          }
          if (frijoles.isNotEmpty) {
            frijoles[0].isSelected = true;
            print('   Default frijoles selected: ${frijoles[0].modifier.name}');
          }
        }

        // Initialize extras
        extras = [
          FoodItem(name: 'Guac', price: '+\$1.79', imagePath: 'assets/shop/37.png'),
          FoodItem(name: 'Avocado', price: '+\$1.79', imagePath: 'assets/shop/38.png'),
          FoodItem(name: 'Queso fundido', price: '+\$1.79', imagePath: 'assets/shop/39.png'),
          FoodItem(name: 'Crema ácida', price: '+\$0.79', imagePath: 'assets/shop/40.png'),
        ];

        bebidas = [
          FoodItem(name: 'Coca Cola', price: '\$1.29', imagePath: 'assets/shop/41.png', quantity: 0),
          FoodItem(name: 'Coca Cola zero', price: '\$1.29', imagePath: 'assets/shop/42.png', quantity: 0),
          FoodItem(name: 'Kolashanpan', price: '\$1.29', imagePath: 'assets/shop/43.png', quantity: 0),
          FoodItem(name: 'Strawberry Lemonade', price: '\$2.99', imagePath: 'assets/shop/44.png', quantity: 0),
          FoodItem(name: 'Botella con agua', price: '\$0.75', imagePath: 'assets/shop/45.png', quantity: 0),
          FoodItem(name: 'San Pellegrino', price: '\$2.99', imagePath: 'assets/shop/46.png', quantity: 0),
        ];

        hazloCombo = [
          FoodItem(name: '8oz Tortilla soup', price: '+\$3.99', imagePath: 'assets/shop/47.png'),
          FoodItem(name: 'Chips n queso', price: '+\$2.99', imagePath: 'assets/shop/48.png'),
          FoodItem(name: 'Chips n Guac', price: '+\$1.99', imagePath: 'assets/shop/49.png'),
        ];

        _isLoading = false;
        print('✅ Loading complete, _isLoading set to false');

        _calculateTotal();
      });

      print('🎉 _loadData completed successfully!');
    } catch (e, stackTrace) {
      print('❌ CRITICAL ERROR in _loadData: $e');
      print('Stack trace: $stackTrace');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _preselectModifiersFromOrderItem(OrderItem orderItem) {
    // Get list of selected modifier IDs from the order item
    final selectedModifierIds = orderItem.selectedModifiers.map((m) => m.id).toSet();

    // Pre-select proteinas
    for (var item in proteinas) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }
    // Ensure at least one proteina is selected
    if (!proteinas.any((p) => p.isSelected) && proteinas.isNotEmpty) {
      proteinas[0].isSelected = true;
    }

    // Pre-select proteinas extras
    for (var item in proteinasExtras) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }

    // Pre-select arroz
    for (var item in arroz) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }
    // Ensure at least one arroz is selected
    if (!arroz.any((a) => a.isSelected) && arroz.isNotEmpty) {
      arroz[0].isSelected = true;
    }

    // Pre-select frijoles
    for (var item in frijoles) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }
    // Ensure at least one frijoles is selected
    if (!frijoles.any((f) => f.isSelected) && frijoles.isNotEmpty) {
      frijoles[0].isSelected = true;
    }

    // Pre-select vegetales
    for (var item in vegetales) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }

    // Pre-select salsas
    for (var item in salsas) {
      item.isSelected = selectedModifierIds.contains(item.modifier.id);
    }
  }

  void _calculateTotal() {
    double total = basePrice;

    // Add proteínas price (selected one)
    for (var item in proteinas) {
      if (item.isSelected) {
        total += item.modifier.price;
        break; // Only one proteína can be selected
      }
    }

    // Add proteínas extras prices
    for (var item in proteinasExtras) {
      if (item.isSelected) {
        total += item.modifier.price;
      }
    }

    // Add vegetales, salsas prices (usually 0)
    for (var item in vegetales) {
      if (item.isSelected) {
        total += item.modifier.price;
      }
    }

    for (var item in salsas) {
      if (item.isSelected) {
        total += item.modifier.price;
      }
    }

    // Add extras
    for (var item in extras) {
      if (item.isSelected) {
        final price = _parsePrice(item.price);
        total += price;
      }
    }

    // Add bebidas
    for (var item in bebidas) {
      if (item.quantity > 0) {
        final price = _parsePrice(item.price);
        total += price * item.quantity;
      }
    }

    // Add hazlo combo
    for (var item in hazloCombo) {
      if (item.isSelected) {
        final price = _parsePrice(item.price);
        total += price;
      }
    }

    setState(() {
      totalPrice = total;
    });
  }

  double _parsePrice(String priceStr) {
    final cleanStr = priceStr.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleanStr) ?? 0.0;
  }

  String _getCategoryDescription() {
    final categoryName = widget.categoryName?.toLowerCase() ?? '';
    switch (categoryName) {
      case 'tacos':
        return 'Tacos a tu estilo. Ármalo como quieras y no olvides el Guac!';
      case 'burritos':
        return 'Tu burrito, tus reglas. Combínalo como quieras... y no olvides el Guac!';
      case 'quesadillas':
        return 'La quesadilla la mandas tú: elige el relleno, salsa… y no olvides el Guac!';
      case 'bowls':
        return 'Todo en un solo bowl: proteína, sabor y actitud a tu manera… y no olvides el Guac!';
      case 'nachos':
        return 'Crunch, queso y todo lo que se te antoje. Arma tus nachos y no olvides el Guac!';
      case 'salads':
        return 'Ligera pero llena de sabor. Crea tu salad como quieras y no olvides el Guac!';
      case 'sides':
        return 'Tus sides, tu upgrade. Suma crunch, queso o extra sabor a tu plato y no olvides el Guac!';
      case 'drinks':
        return 'Refrescante o burbujeante: tú eliges tu drink!';
      case 'birria':
        return 'Birria bien jugosa, queso derretido y tortilla calientita: puro comfort en cada bocado… y no olvides el Guac!';
      case 'party packs':
        return 'Más amigos, más comida, más antojo: arma tu party pack a tu modo y no olvides el Guac!';
      default:
        return 'Tu burrito, tus reglas. Combínalo como quieras... y no olvides el Guac!';
    }
  }

  void _toggleItemSelection(List<dynamic> section, int index, String sectionName) {
    setState(() {
      if (sectionName == 'PROTEÍNAS' || sectionName == 'ARROZ' || sectionName == 'FRIJOLES') {
        // Single selection - always keep one selected
        for (int i = 0; i < section.length; i++) {
          if (section[i] is ModifierWithSelection) {
            section[i].isSelected = (i == index);
          }
        }
      } else {
        // Multi selection
        if (section[index] is ModifierWithSelection) {
          section[index].isSelected = !section[index].isSelected;
        } else if (section[index] is FoodItem) {
          section[index] = section[index].copyWith(
            isSelected: !section[index].isSelected,
          );
        }
      }
      _calculateTotal();
    });
  }

  void _changeQuantity(List<FoodItem> section, int index, bool increment) {
    setState(() {
      final currentQuantity = section[index].quantity;
      if (increment) {
        section[index] = section[index].copyWith(
          quantity: currentQuantity + 1,
          isSelected: true,
        );
      } else {
        if (currentQuantity > 0) {
          final newQuantity = currentQuantity - 1;
          section[index] = section[index].copyWith(
            quantity: newQuantity,
            isSelected: newQuantity > 0,
          );
        }
      }
      _calculateTotal();
    });
  }

  Future<void> _addToCart() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor inicia sesión')),
        );
        return;
      }

      // Collect all selected modifiers
      List<OrderItemModifier> selectedModifiers = [];

      // Add selected proteína
      for (var item in proteinas) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      // Add selected proteínas extras
      for (var item in proteinasExtras) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      // Add selected arroz
      for (var item in arroz) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      // Add selected frijoles
      for (var item in frijoles) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      // Add selected vegetales
      for (var item in vegetales) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      // Add selected salsas
      for (var item in salsas) {
        if (item.isSelected) {
          selectedModifiers.add(OrderItemModifier.fromModifier(item.modifier));
        }
      }

      final bool isEditing = widget.editingOrderItem != null;

      // Create order item - use existing ID if editing, otherwise generate new
      final orderItem = OrderItem(
        id: isEditing ? widget.editingOrderItem!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        menuItemId: _menuItem?.id ?? widget.editingOrderItem?.menuItemId ?? 'burrito_grilled_chicken',
        menuItemName: _menuItem?.name ?? widget.editingOrderItem?.menuItemName ?? widget.categoryName ?? 'Burrito Grilled chicken',
        menuItemImage: _menuItem?.imagePath ?? widget.editingOrderItem?.menuItemImage ?? widget.categoryImagePath ?? 'assets/shop/11.png',
        categoryId: widget.categoryId ?? widget.editingOrderItem?.categoryId ?? 'burrito',
        basePrice: basePrice,
        quantity: widget.editingOrderItem?.quantity ?? 1,
        selectedModifiers: selectedModifiers,
        totalPrice: totalPrice * (widget.editingOrderItem?.quantity ?? 1),
      );

      // Debug: Print order item details
      print('🛒 ${isEditing ? "Updating" : "Adding to"} cart:');
      print('   Name: ${orderItem.menuItemName}');
      print('   Image: ${orderItem.menuItemImage}');
      print('   Price: \$${orderItem.totalPrice}');

      if (isEditing) {
        // Remove old item and add updated one (using same ID will replace it)
        await _cartService.removeFromCart(user.uid, widget.editingOrderItem!.id);
      }

      // Add to cart (new or updated item)
      await _cartService.addToCart(user.uid, orderItem);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? '¡Producto actualizado!' : '¡Agregado a tu bolsa!'),
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF5E8A75),
          ),
        );

        // Navigate back
        if (isEditing) {
          Navigator.of(context).pop(); // Just go back to bag
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } catch (e) {
      print('Error adding to cart: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: CustomBackButton(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
          title: Text(
            widget.categoryName ?? 'Burrito',
            style: const TextStyle(
              color: Color(0xFF2B475C),
              fontSize: 18,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF5E8A75)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 61,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CustomBackButton(
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: Transform.translate(
          offset: const Offset(0, 5),
          child: Container(
            width: 71,
            height: 24,
            alignment: Alignment.center,
            child: Text(
              widget.categoryName ?? 'Burrito',
              style: const TextStyle(
                color: Color(0xFF2B475C),
                fontSize: 18,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Menu item image and description
            Padding(
              padding: EdgeInsets.all(context.responsive.wp(5.3)),
              child: Column(
                children: [
                  Image.asset(
                    _menuItem?.imagePath ?? widget.categoryImagePath ?? 'assets/shop/11.png',
                    width: context.responsive.wp(74.7),
                    height: context.responsive.hp(25),
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: context.responsive.hp(2)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _menuItem?.description ?? _getCategoryDescription(),
                          style: TextStyle(
                            color: const Color(0xFF4E4D4D).withOpacity(0.8),
                            fontSize: context.responsive.sp(13),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                      SizedBox(width: context.responsive.wp(3.2)),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: AppSizes.iconSmall(context),
                            color: const Color(0xFF5E8A75),
                          ),
                          SizedBox(width: context.responsive.wp(1)),
                          Text(
                            '${_menuItem?.prepTime ?? 15} min',
                            style: TextStyle(
                              color: const Color(0xFF4E4D4D).withOpacity(0.8),
                              fontSize: context.responsive.sp(13),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),

            // Proteínas section
            if (proteinas.isNotEmpty) ...[
              FoodSectionWidget(
                title: 'PROTEÍNAS',
                subtitle: 'Requerido: Elige 1 opción',
                items: proteinas.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: m.modifier.price > 0 ? '\$${m.modifier.price.toStringAsFixed(2)}' : '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(proteinas, index, 'PROTEÍNAS'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Proteínas extras section
            if (proteinasExtras.isNotEmpty) ...[
              FoodSectionWidget(
                title: '+ PROTEÍNAS EXTRAS',
                subtitle: 'Opcional: Elige hasta 4 opciones',
                items: proteinasExtras.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: m.modifier.price > 0 ? '+\$${m.modifier.price.toStringAsFixed(2)}' : '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(proteinasExtras, index, '+ PROTEÍNAS EXTRAS'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Arroz section
            if (arroz.isNotEmpty) ...[
              FoodSectionWidget(
                title: 'ARROZ',
                subtitle: 'Requerido: Elige 1 opción',
                items: arroz.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(arroz, index, 'ARROZ'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Frijoles section
            if (frijoles.isNotEmpty) ...[
              FoodSectionWidget(
                title: 'FRIJOLES',
                subtitle: 'Requerido: Elige 1 opción',
                items: frijoles.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(frijoles, index, 'FRIJOLES'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Vegetales section
            if (vegetales.isNotEmpty) ...[
              FoodSectionWidget(
                title: 'VEGETALES',
                subtitle: 'Opcional: Elige hasta 9 opciones',
                items: vegetales.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(vegetales, index, 'VEGETALES'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Salsas section
            if (salsas.isNotEmpty) ...[
              FoodSectionWidget(
                title: 'SALSAS',
                subtitle: 'Opcional: Elige hasta 2 opciones',
                items: salsas.map((m) => FoodItem(
                  name: m.modifier.name,
                  price: '',
                  imagePath: m.modifier.imagePath,
                  isSelected: m.isSelected,
                )).toList(),
                onItemTap: (index) => _toggleItemSelection(salsas, index, 'SALSAS'),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
            ],

            // Extras section
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(5.3),
                context.responsive.hp(2.5),
                context.responsive.wp(5.3),
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EXTRAS',
                    style: TextStyle(
                      color: const Color(0xFF5E8A75),
                      fontSize: context.responsive.sp(13),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'DON\'T FORGET THE GUAC!',
                    style: TextStyle(
                      color: const Color(0xFF2B475C).withOpacity(0.8),
                      fontSize: context.responsive.sp(11),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            FoodSectionWidget(
              title: '',
              items: extras,
              onItemTap: (index) => _toggleItemSelection(extras, index, 'EXTRAS'),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),

            // Agrega a tu orden header
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(5.3),
                context.responsive.hp(3),
                context.responsive.wp(5.3),
                context.responsive.hp(2),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Agrega a tu orden',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(20),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            FoodSectionWidget(
              title: 'BEBIDAS',
              subtitle: 'Opcional',
              items: bebidas,
              showQuantityControls: true,
              onItemTap: (index) => _toggleItemSelection(bebidas, index, 'BEBIDAS'),
              onQuantityChange: (index, increment) => _changeQuantity(bebidas, index, increment),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),

            // Hazlo combo section
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(5.3),
                context.responsive.hp(3),
                context.responsive.wp(5.3),
                context.responsive.hp(2),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Hazlo combo',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(20),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            FoodSectionWidget(
              title: 'COMPLEMENTA TU ORDEN',
              subtitle: 'Opcional',
              items: hazloCombo,
              onItemTap: (index) => _toggleItemSelection(hazloCombo, index, 'HAZLO COMBO'),
            ),

            // Bottom button
            SizedBox(height: context.responsive.hp(3)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(5.3),
                0,
                context.responsive.wp(5.3),
                context.responsive.hp(4),
              ),
              child: ElevatedButton(
                onPressed: _addToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5E8A75),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    vertical: context.responsive.hp(2.2),
                    horizontal: context.responsive.wp(6.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.editingOrderItem != null ? 'Actualizar producto' : 'Agregar a mi bolsa',
                          style: TextStyle(
                            fontSize: context.responsive.sp(15),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(0.5)),
                        Text(
                          'Subtotal \$${totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: context.responsive.sp(14),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: context.responsive.wp(4.3)),
                    Image.asset(
                      'assets/shop/50.png',
                      width: AppSizes.iconLarge(context),
                      height: AppSizes.iconLarge(context),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper class to wrap Modifier with selection state
class ModifierWithSelection {
  final Modifier modifier;
  bool isSelected;

  ModifierWithSelection(this.modifier, {this.isSelected = false});
}
