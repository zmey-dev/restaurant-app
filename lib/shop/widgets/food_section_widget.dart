import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class FoodItem {
  final String name;
  final String price;
  final String imagePath;
  final bool isSelected;
  final int quantity;

  FoodItem({
    required this.name,
    required this.price,
    required this.imagePath,
    this.isSelected = false,
    this.quantity = 0,
  });

  FoodItem copyWith({bool? isSelected, int? quantity}) {
    return FoodItem(
      name: name,
      price: price,
      imagePath: imagePath,
      isSelected: isSelected ?? this.isSelected,
      quantity: quantity ?? this.quantity,
    );
  }
}

class FoodSectionWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<FoodItem> items;
  final bool isRequired;
  final int? maxSelections;
  final Function(int index) onItemTap;
  final bool showQuantityControls;
  final Function(int index, bool increment)? onQuantityChange;

  const FoodSectionWidget({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
    this.isRequired = false,
    this.maxSelections,
    required this.onItemTap,
    this.showQuantityControls = false,
    this.onQuantityChange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.fromLTRB(
              AppSizes.spacingLarge(context) - context.responsive.wp(0.5),
              AppSizes.spacingLarge(context) - context.responsive.wp(0.5),
              AppSizes.spacingLarge(context) - context.responsive.wp(0.5),
              context.responsive.wp(3.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xFF5E8A75),
                    fontSize: context.responsive.sp(13),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                if (subtitle != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsive.wp(3.2),
                      vertical: AppSizes.spacingXSmall(context),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B475C),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
                    ),
                    child: Text(
                      subtitle!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.responsive.sp(9),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Items list
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Builder(
            builder: (context) => GestureDetector(
              onTap: () => onItemTap(index),
              child: Container(
                color: item.isSelected
                    ? const Color(0xFFD4E5DD)
                    : Colors.white,
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      // Left green indicator bar
                      Container(
                        width: context.responsive.wp(1.3),
                        color: item.isSelected
                            ? const Color(0xFF5E8A75)
                            : Colors.transparent,
                      ),
                    // Content area
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.responsive.wp(4),
                          vertical: AppSizes.spacingMedium(context),
                        ),
                        child: Row(
                          children: [
                            // Food image - larger size
                            Container(
                              width: context.responsive.wp(19.2),
                              height: context.responsive.wp(19.2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                              ),
                              child: Image.asset(
                                item.imagePath,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: AppSizes.spacingMedium(context)),
                            // Food name and price
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      color: const Color(0xFF2B475C),
                                      fontSize: context.responsive.sp(16),
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (item.price.isNotEmpty)
                                    Text(
                                      item.price,
                                      style: TextStyle(
                                        color: const Color(0xFF4E4D4D).withOpacity(0.7),
                                        fontSize: context.responsive.sp(14),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // Quantity controls
                            if (showQuantityControls)
                              Row(
                                children: [
                                  // Decrease button
                                  GestureDetector(
                                    onTap: () {
                                      if (item.quantity > 0 && onQuantityChange != null) {
                                        onQuantityChange!(index, false);
                                      }
                                    },
                                    child: Container(
                                      width: context.responsive.wp(8.5),
                                      height: context.responsive.wp(8.5),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFFD0D0D0),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.remove,
                                        size: context.responsive.wp(4.8),
                                        color: const Color(0xFF2B475C),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: context.responsive.wp(3.2)),
                                  // Quantity display
                                  Text(
                                    '${item.quantity}',
                                    style: TextStyle(
                                      color: const Color(0xFF2B475C),
                                      fontSize: context.responsive.sp(16),
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: context.responsive.wp(3.2)),
                                  // Increase button
                                  GestureDetector(
                                    onTap: () {
                                      if (onQuantityChange != null) {
                                        onQuantityChange!(index, true);
                                      }
                                    },
                                    child: Container(
                                      width: context.responsive.wp(8.5),
                                      height: context.responsive.wp(8.5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF5E8A75),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.add,
                                        size: context.responsive.wp(4.8),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
