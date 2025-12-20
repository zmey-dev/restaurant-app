import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: context.responsive.wp(5.3),
                vertical: context.responsive.hp(2),
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                  SizedBox(width: context.responsive.wp(4.3)),
                  Text(
                    'Términos y condiciones',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(20),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(context.responsive.wp(5.3)),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.responsive.wp(4.3)),
                  ),
                  padding: EdgeInsets.all(context.responsive.wp(6.4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and date
                      Text(
                        'Última actualización',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(0.5)),
                      Text(
                        '28 Agosto, 2025',
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Logo
                      Image.asset(
                        'assets/logo.png',
                        width: context.responsive.wp(21.3),
                        height: context.responsive.wp(21.3),
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Section 1
                      _buildSectionTitle(context, '1. Aceptación de los Términos'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Al acceder y utilizar la aplicación móvil de Pico de Gallo, usted acepta estos términos y condiciones en su totalidad. Si no está de acuerdo con estos términos, por favor no utilice nuestra aplicación.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 2
                      _buildSectionTitle(context, '2. Uso del Servicio'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Nuestra aplicación le permite realizar pedidos de comida para recoger en el restaurante o para entrega a domicilio. Usted se compromete a proporcionar información precisa y actualizada al utilizar nuestros servicios.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 3
                      _buildSectionTitle(context, '3. Cuenta de Usuario'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Para utilizar ciertas funciones de la aplicación, deberá crear una cuenta. Usted es responsable de mantener la confidencialidad de su cuenta y contraseña, y de todas las actividades que ocurran bajo su cuenta.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 4
                      _buildSectionTitle(context, '4. Programa de Lealtad (Gallos Rewards)'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Los puntos acumulados en el programa Gallos Rewards tienen una validez de 1 año desde su fecha de obtención. Los puntos no son transferibles y no tienen valor monetario fuera del programa.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 5
                      _buildSectionTitle(context, '5. Pagos y Precios'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Todos los precios mostrados incluyen los impuestos aplicables. Los pagos se procesan de forma segura a través de nuestros proveedores de pago autorizados. Nos reservamos el derecho de modificar los precios sin previo aviso.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 6
                      _buildSectionTitle(context, '6. Cancelaciones y Reembolsos'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Las solicitudes de cancelación deben realizarse antes de que el pedido entre en preparación. Los reembolsos se procesarán según el método de pago original dentro de los plazos establecidos por su entidad financiera.',
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),
                      // Section 7
                      _buildSectionTitle(context, '7. Contacto'),
                      SizedBox(height: context.responsive.hp(1)),
                      _buildParagraph(context,
                        'Para cualquier consulta sobre estos términos y condiciones, puede contactarnos a través de la sección de comentarios en la aplicación o visitando cualquiera de nuestras sucursales.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: const Color(0xFF2B475C),
        fontSize: context.responsive.sp(15),
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildParagraph(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        color: const Color(0xFF6B6B6B),
        fontSize: context.responsive.sp(14),
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
    );
  }
}
