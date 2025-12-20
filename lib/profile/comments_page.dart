import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';

class CommentsPage extends StatefulWidget {
  const CommentsPage({super.key});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final TextEditingController _orderNumberController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _orderNumberController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _showSuccessModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
          ),
          child: Padding(
            padding: EdgeInsets.all(context.responsive.wp(8)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Message icon
                Image.asset(
                  'assets/profil/7.png',
                  width: context.responsive.wp(21.3),
                  height: context.responsive.wp(21.3),
                ),
                SizedBox(height: context.responsive.hp(2.5)),
                // Success title
                Text(
                  '¡Mensaje enviado!',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(20),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.responsive.hp(1.5)),
                // Success message
                Text(
                  'Gracias por escribirnos. Pronto tendrás\nnoticias de nuestro equipo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF6B6B6B),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: context.responsive.hp(3)),
                // Listo button
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight(context),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext); // Close dialog
                      Navigator.pop(context); // Go back to profile page
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B9B87),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.wp(8)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Listo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.responsive.sp(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CustomBackButton(
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: Text(
          'Comentarios',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(24),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(context.responsive.wp(5.3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Número de orden section
            Text(
              'Número de orden',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.responsive.hp(1.5)),
            // Order number input field
            TextField(
              controller: _orderNumberController,
              decoration: InputDecoration(
                hintText: 'Ingresar número',
                hintStyle: TextStyle(
                  color: const Color(0xFFB0B0B0),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.responsive.wp(4.3),
                  vertical: context.responsive.hp(1.8),
                ),
              ),
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(14),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: context.responsive.hp(3)),
            // Cuéntanos section
            Text(
              'Cuéntanos, ¿qué pasó con tu orden?',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.responsive.hp(1.5)),
            // Comment text area
            TextField(
              controller: _commentController,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'Escribe aquí...',
                hintStyle: TextStyle(
                  color: const Color(0xFFB0B0B0),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.all(context.responsive.wp(4.3)),
                alignLabelWithHint: true,
              ),
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(14),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(),
            // Enviar button
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight(context),
              child: ElevatedButton(
                onPressed: () {
                  // Handle send comment
                  if (_orderNumberController.text.isNotEmpty &&
                      _commentController.text.isNotEmpty) {
                    _showSuccessModal(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B9B87),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.responsive.wp(8)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Enviar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: context.responsive.hp(2.5)),
          ],
        ),
      ),
    );
  }
}
