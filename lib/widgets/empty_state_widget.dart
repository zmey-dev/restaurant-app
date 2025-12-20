import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

/// A reusable widget for displaying empty state screens
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final String? imagePath;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonText,
    this.onButtonPressed,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.responsive.wp(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon or Image
            if (imagePath != null)
              Image.asset(
                imagePath!,
                width: context.responsive.wp(35),
                height: context.responsive.wp(35),
                fit: BoxFit.contain,
              )
            else
              Container(
                width: context.responsive.wp(28),
                height: context.responsive.wp(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: context.responsive.wp(14),
                  color: const Color(0xFF5E8A75).withValues(alpha: 0.6),
                ),
              ),
            SizedBox(height: context.responsive.hp(3)),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(20),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),

            // Subtitle
            if (subtitle != null) ...[
              SizedBox(height: context.responsive.hp(1.5)),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF4E4D4D).withValues(alpha: 0.7),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],

            // Action Button
            if (buttonText != null && onButtonPressed != null) ...[
              SizedBox(height: context.responsive.hp(4)),
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: onButtonPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    buttonText!,
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Factory constructors for common empty states

  /// Empty cart state
  factory EmptyStateWidget.cart({VoidCallback? onExplore}) {
    return EmptyStateWidget(
      icon: Icons.shopping_bag_outlined,
      title: 'Tu bolsa esta vacia',
      subtitle: 'Agrega productos deliciosos para comenzar tu pedido',
      buttonText: 'Explorar menu',
      onButtonPressed: onExplore,
    );
  }

  /// No orders state
  factory EmptyStateWidget.orders({VoidCallback? onExplore}) {
    return EmptyStateWidget(
      icon: Icons.receipt_long_outlined,
      title: 'No tienes pedidos',
      subtitle: 'Cuando hagas tu primer pedido, aparecera aqui',
      buttonText: 'Hacer mi primer pedido',
      onButtonPressed: onExplore,
    );
  }

  /// No addresses state
  factory EmptyStateWidget.addresses({VoidCallback? onAdd}) {
    return EmptyStateWidget(
      icon: Icons.location_on_outlined,
      title: 'Sin direcciones guardadas',
      subtitle: 'Agrega una direccion para recibir tus pedidos',
      buttonText: 'Agregar direccion',
      onButtonPressed: onAdd,
    );
  }

  /// No cards state
  factory EmptyStateWidget.cards({VoidCallback? onAdd}) {
    return EmptyStateWidget(
      icon: Icons.credit_card_outlined,
      title: 'Sin tarjetas guardadas',
      subtitle: 'Agrega una tarjeta para pagar mas rapido',
      buttonText: 'Agregar tarjeta',
      onButtonPressed: onAdd,
    );
  }

  /// No notifications state
  factory EmptyStateWidget.notifications() {
    return const EmptyStateWidget(
      icon: Icons.notifications_none_outlined,
      title: 'Sin notificaciones',
      subtitle: 'Cuando tengas nuevas notificaciones, apareceran aqui',
    );
  }

  /// Search no results state
  factory EmptyStateWidget.noResults({String? query}) {
    return EmptyStateWidget(
      icon: Icons.search_off_outlined,
      title: 'Sin resultados',
      subtitle: query != null
          ? 'No encontramos resultados para "$query"'
          : 'No encontramos lo que buscas',
    );
  }

  /// Error state with retry
  factory EmptyStateWidget.error({VoidCallback? onRetry}) {
    return EmptyStateWidget(
      icon: Icons.error_outline,
      title: 'Algo salio mal',
      subtitle: 'No pudimos cargar la informacion. Por favor, intenta de nuevo.',
      buttonText: 'Reintentar',
      onButtonPressed: onRetry,
    );
  }

  /// No internet state
  factory EmptyStateWidget.noInternet({VoidCallback? onRetry}) {
    return EmptyStateWidget(
      icon: Icons.wifi_off_outlined,
      title: 'Sin conexion',
      subtitle: 'Verifica tu conexion a internet e intenta de nuevo.',
      buttonText: 'Reintentar',
      onButtonPressed: onRetry,
    );
  }
}
