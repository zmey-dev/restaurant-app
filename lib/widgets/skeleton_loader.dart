import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

/// A shimmer effect widget for skeleton loading animations
class ShimmerWidget extends StatefulWidget {
  final Widget child;

  const ShimmerWidget({super.key, required this.child});

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Color(0xFFE8E8E8),
                Color(0xFFF5F5F5),
                Color(0xFFE8E8E8),
              ],
              stops: [
                0.0,
                0.5 + _animation.value * 0.2,
                1.0,
              ],
              transform: _SlidingGradientTransform(
                slidePercent: _animation.value,
              ),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}

/// A skeleton box placeholder
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE8E8E8),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// A skeleton for list items
class SkeletonListItem extends StatelessWidget {
  final bool hasImage;
  final bool hasSubtitle;

  const SkeletonListItem({
    super.key,
    this.hasImage = true,
    this.hasSubtitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsive.wp(4),
          vertical: context.responsive.hp(1.5),
        ),
        child: Row(
          children: [
            if (hasImage) ...[
              SkeletonBox(
                width: context.responsive.wp(15),
                height: context.responsive.wp(15),
                borderRadius: 12,
              ),
              SizedBox(width: context.responsive.wp(3)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(
                    width: double.infinity,
                    height: context.responsive.hp(2),
                  ),
                  if (hasSubtitle) ...[
                    SizedBox(height: context.responsive.hp(1)),
                    SkeletonBox(
                      width: context.responsive.wp(40),
                      height: context.responsive.hp(1.5),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A skeleton for product cards (menu items)
class SkeletonProductCard extends StatelessWidget {
  const SkeletonProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        width: context.responsive.wp(40),
        margin: EdgeInsets.only(right: context.responsive.wp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(
              width: double.infinity,
              height: context.responsive.wp(35),
              borderRadius: 16,
            ),
            SizedBox(height: context.responsive.hp(1.5)),
            SkeletonBox(
              width: context.responsive.wp(30),
              height: context.responsive.hp(2),
            ),
            SizedBox(height: context.responsive.hp(0.8)),
            SkeletonBox(
              width: context.responsive.wp(20),
              height: context.responsive.hp(1.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// A skeleton for order history items
class SkeletonOrderItem extends StatelessWidget {
  const SkeletonOrderItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        padding: EdgeInsets.all(context.responsive.wp(4)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(
                  width: context.responsive.wp(25),
                  height: context.responsive.hp(2),
                ),
                SkeletonBox(
                  width: context.responsive.wp(20),
                  height: context.responsive.hp(3),
                  borderRadius: 20,
                ),
              ],
            ),
            SizedBox(height: context.responsive.hp(2)),
            SkeletonBox(
              width: context.responsive.wp(50),
              height: context.responsive.hp(1.5),
            ),
            SizedBox(height: context.responsive.hp(1)),
            SkeletonBox(
              width: context.responsive.wp(35),
              height: context.responsive.hp(1.5),
            ),
            SizedBox(height: context.responsive.hp(2)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(
                  width: context.responsive.wp(20),
                  height: context.responsive.hp(2),
                ),
                SkeletonBox(
                  width: context.responsive.wp(30),
                  height: context.responsive.hp(4.5),
                  borderRadius: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A skeleton for cart items
class SkeletonCartItem extends StatelessWidget {
  const SkeletonCartItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        padding: EdgeInsets.all(context.responsive.wp(3)),
        child: Row(
          children: [
            SkeletonBox(
              width: context.responsive.wp(20),
              height: context.responsive.wp(20),
              borderRadius: 12,
            ),
            SizedBox(width: context.responsive.wp(3)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(
                    width: double.infinity,
                    height: context.responsive.hp(2),
                  ),
                  SizedBox(height: context.responsive.hp(0.8)),
                  SkeletonBox(
                    width: context.responsive.wp(25),
                    height: context.responsive.hp(1.5),
                  ),
                  SizedBox(height: context.responsive.hp(1.5)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(
                        width: context.responsive.wp(15),
                        height: context.responsive.hp(2),
                      ),
                      SkeletonBox(
                        width: context.responsive.wp(25),
                        height: context.responsive.hp(4),
                        borderRadius: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A skeleton for profile page
class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Column(
        children: [
          // Avatar
          Container(
            width: context.responsive.wp(25),
            height: context.responsive.wp(25),
            decoration: const BoxDecoration(
              color: Color(0xFFE8E8E8),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(height: context.responsive.hp(2)),
          // Name
          SkeletonBox(
            width: context.responsive.wp(40),
            height: context.responsive.hp(2.5),
          ),
          SizedBox(height: context.responsive.hp(4)),
          // Menu items
          ...List.generate(
            5,
            (index) => Padding(
              padding: EdgeInsets.symmetric(
                vertical: context.responsive.hp(1.5),
              ),
              child: Row(
                children: [
                  SkeletonBox(
                    width: context.responsive.wp(10),
                    height: context.responsive.wp(10),
                    borderRadius: 20,
                  ),
                  SizedBox(width: context.responsive.wp(4)),
                  Expanded(
                    child: SkeletonBox(
                      height: context.responsive.hp(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
