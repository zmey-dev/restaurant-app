import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';
import '../../models/order_item_model.dart';

class BagOrderItemWidget extends StatelessWidget {
  final OrderItem orderItem;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final Function(int)? onQuantityChanged;

  const BagOrderItemWidget({
    super.key,
    required this.orderItem,
    this.onEdit,
    this.onDelete,
    this.onQuantityChanged,
  });

  String _buildIngredientDescription() {
    List<String> parts = [];

    // Group modifiers by type
    Map<String, List<OrderItemModifier>> grouped = {};
    for (var modifier in orderItem.selectedModifiers) {
      if (!grouped.containsKey(modifier.modifierType)) {
        grouped[modifier.modifierType] = [];
      }
      grouped[modifier.modifierType]!.add(modifier);
    }

    // Add each type
    if (grouped['arroz']?.isNotEmpty ?? false) {
      parts.add('Arroz ${grouped['arroz']!.first.name.toLowerCase()}');
    }

    if (grouped['frijoles']?.isNotEmpty ?? false) {
      parts.add('frijoles ${grouped['frijoles']!.first.name.toLowerCase()}');
    }

    if (grouped['vegetales']?.isNotEmpty ?? false) {
      parts.add(grouped['vegetales']!.map((v) => v.name.toLowerCase()).join(', '));
    }

    if (grouped['salsas']?.isNotEmpty ?? false) {
      parts.add('salsa ${grouped['salsas']!.map((s) => s.name.toLowerCase()).join(', ')}');
    }

    // Add extras with prices
    for (var type in ['extras', 'proteinas_extras']) {
      if (grouped[type]?.isNotEmpty ?? false) {
        for (var item in grouped[type]!) {
          if (item.price > 0) {
            parts.add('${item.name}: +\$${item.price.toStringAsFixed(2)}');
          }
        }
      }
    }

    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        context.responsive.wp(5.3),
        context.responsive.hp(2.5),
        context.responsive.wp(5.3),
        0,
      ),
      padding: EdgeInsets.all(context.responsive.wp(4.3)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.responsive.wp(4.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: context.responsive.wp(2.7),
            offset: Offset(0, context.responsive.hp(0.25)),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Food image
          ClipRRect(
            borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
            child: Image.asset(
              orderItem.menuItemImage,
              width: context.responsive.wp(21.3),
              height: context.responsive.wp(21.3),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: context.responsive.wp(21.3),
                  height: context.responsive.wp(21.3),
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.fastfood),
                );
              },
            ),
          ),
          SizedBox(width: context.responsive.wp(3.2)),
          // Item details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        orderItem.menuItemName,
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '\$${orderItem.totalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.responsive.hp(0.5)),
                Text(
                  'Total \$${(orderItem.totalPrice / orderItem.quantity).toStringAsFixed(2)}',
                  style: TextStyle(
                    color: const Color(0xFF4E4D4D).withOpacity(0.6),
                    fontSize: context.responsive.sp(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: context.responsive.hp(1)),
                // Ingredients list
                Text(
                  _buildIngredientDescription(),
                  style: TextStyle(
                    color: const Color(0xFF4E4D4D).withOpacity(0.7),
                    fontSize: context.responsive.sp(11),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: context.responsive.hp(1.5)),
                // Quantity controls and actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Quantity counter
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              if (orderItem.quantity > 1 && onQuantityChanged != null) {
                                onQuantityChanged!(orderItem.quantity - 1);
                              } else if (orderItem.quantity == 1 && onDelete != null) {
                                onDelete!();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.responsive.wp(3.2),
                                vertical: context.responsive.hp(0.75),
                              ),
                              child: Icon(
                                Icons.remove,
                                size: context.responsive.sp(16),
                                color: const Color(0xFF2B475C),
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.responsive.wp(3.2),
                              vertical: context.responsive.hp(0.75),
                            ),
                            child: Text(
                              '${orderItem.quantity}',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              if (onQuantityChanged != null) {
                                onQuantityChanged!(orderItem.quantity + 1);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.responsive.wp(3.2),
                                vertical: context.responsive.hp(0.75),
                              ),
                              child: Icon(
                                Icons.add,
                                size: context.responsive.sp(16),
                                color: const Color(0xFF2B475C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Edit and Delete buttons
                    Row(
                      children: [
                        if (onEdit != null)
                          InkWell(
                            onTap: onEdit,
                            child: Padding(
                              padding: EdgeInsets.all(context.responsive.wp(2.1)),
                              child: Icon(
                                Icons.edit_outlined,
                                size: context.responsive.sp(20),
                                color: const Color(0xFF2B475C),
                              ),
                            ),
                          ),
                        SizedBox(width: context.responsive.wp(2.1)),
                        if (onDelete != null)
                          InkWell(
                            onTap: () {
                              // Show confirmation dialog
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return Dialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(context.responsive.wp(6.4)),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Eliminar producto',
                                            style: TextStyle(
                                              color: const Color(0xFF2B475C),
                                              fontSize: context.responsive.sp(18),
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(height: context.responsive.hp(2)),
                                          Text(
                                            '¿Estás seguro de que quieres eliminar este producto?',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: const Color(0xFF4E4D4D),
                                              fontSize: context.responsive.sp(14),
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w400,
                                              height: 1.4,
                                            ),
                                          ),
                                          SizedBox(height: context.responsive.hp(3)),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () => Navigator.pop(dialogContext),
                                                  style: OutlinedButton.styleFrom(
                                                    side: const BorderSide(
                                                      color: Color(0xFF5E8A75),
                                                      width: 1.5,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(25),
                                                    ),
                                                    padding: EdgeInsets.symmetric(
                                                      vertical: context.responsive.hp(1.5),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Cancelar',
                                                    style: TextStyle(
                                                      color: const Color(0xFF5E8A75),
                                                      fontSize: context.responsive.sp(14),
                                                      fontFamily: 'Poppins',
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: context.responsive.wp(3.2)),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.pop(dialogContext);
                                                    onDelete!();
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: const Color(0xFF5E8A75),
                                                    foregroundColor: Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(25),
                                                    ),
                                                    padding: EdgeInsets.symmetric(
                                                      vertical: context.responsive.hp(1.5),
                                                    ),
                                                    elevation: 0,
                                                  ),
                                                  child: Text(
                                                    'Eliminar',
                                                    style: TextStyle(
                                                      fontSize: context.responsive.sp(14),
                                                      fontFamily: 'Poppins',
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.all(context.responsive.wp(2.1)),
                              child: Icon(
                                Icons.delete_outline,
                                size: context.responsive.sp(20),
                                color: const Color(0xFF2B475C),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
