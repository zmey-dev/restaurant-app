import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../services/user_service.dart';

class MyAddressesPage extends StatefulWidget {
  const MyAddressesPage({super.key});

  @override
  State<MyAddressesPage> createState() => _MyAddressesPageState();
}

class _MyAddressesPageState extends State<MyAddressesPage> {
  final UserService _userService = UserService();

  void _showAddressOptionsModal(BuildContext context, Map<String, dynamic> address) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext modalContext) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.responsive.wp(5.3)),
              topRight: Radius.circular(context.responsive.wp(5.3)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: context.responsive.hp(1.5)),
                width: context.responsive.wp(10.7),
                height: context.responsive.hp(0.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(context.responsive.wp(0.5)),
                ),
              ),
              SizedBox(height: context.responsive.hp(2.5)),
              // Use as delivery address option
              _buildModalOption(
                context: context,
                icon: Icons.location_on_outlined,
                text: 'Usar como dirección de entrega',
                onTap: () async {
                  Navigator.pop(modalContext);
                  final result = await _userService.setDefaultAddress(address['id']);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? ''),
                        backgroundColor: result['success'] == true
                            ? const Color(0xFF6B9B87)
                            : Colors.red,
                      ),
                    );
                  }
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E5E5)),
              // Edit address option
              _buildModalOption(
                context: context,
                icon: Icons.edit_outlined,
                text: 'Editar esta dirección',
                onTap: () {
                  Navigator.pop(modalContext);
                  _showEditAddressDialog(address);
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E5E5)),
              // Delete address option
              _buildModalOption(
                context: context,
                icon: Icons.close,
                text: 'Borrar esta dirección',
                onTap: () {
                  Navigator.pop(modalContext);
                  _showDeleteConfirmation(address['id'], address['title'] ?? '');
                },
              ),
              SizedBox(height: context.responsive.hp(2.5)),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(String addressId, String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Eliminar dirección',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar "$title"?',
            style: const TextStyle(
              color: Color(0xFF4E4D4D),
              fontFamily: 'Poppins',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final result = await _userService.deleteAddress(addressId);
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? ''),
                      backgroundColor: result['success'] == true
                          ? const Color(0xFF6B9B87)
                          : Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE85D4F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Eliminar',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditAddressDialog(Map<String, dynamic> address) {
    final titleController = TextEditingController(text: address['title'] ?? '');
    final addressController = TextEditingController(text: address['address'] ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Editar dirección',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej: Casa, Oficina)',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final result = await _userService.updateAddress(
                  addressId: address['id'],
                  title: titleController.text,
                  address: addressController.text,
                );
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? ''),
                      backgroundColor: result['success'] == true
                          ? const Color(0xFF6B9B87)
                          : Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B9B87),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Guardar',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddAddressDialog() {
    final titleController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Nueva dirección',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej: Casa, Oficina)',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty || addressController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Por favor completa todos los campos'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                Navigator.pop(context);
                final result = await _userService.addAddress(
                  title: titleController.text,
                  address: addressController.text,
                );
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? ''),
                      backgroundColor: result['success'] == true
                          ? const Color(0xFF6B9B87)
                          : Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B9B87),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Agregar',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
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
          'Mis direcciones',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(24),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _userService.getUserAddresses(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6B9B87)),
                  );
                }

                final addresses = snapshot.data ?? [];

                if (addresses.isEmpty) {
                  // Empty state UI
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: context.responsive.wp(20),
                          color: const Color(0xFFBDBDBD),
                        ),
                        SizedBox(height: context.responsive.hp(3)),
                        Text(
                          'No tienes direcciones',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'guardadas',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Text(
                          'Agrega una dirección para tus entregas',
                          style: TextStyle(
                            color: const Color(0xFF4E4D4D).withOpacity(0.7),
                            fontSize: context.responsive.sp(13),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(context.responsive.wp(5.3)),
                  itemCount: addresses.length,
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: context.responsive.hp(1.9)),
                      child: _buildAddressCard(
                        context: context,
                        iconType: address['iconType'] ?? 'home',
                        title: address['title'] ?? '',
                        address: address['address'] ?? '',
                        isSelected: address['isDefault'] == true,
                        onTap: () {},
                        onMenuTap: () => _showAddressOptionsModal(context, address),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Add new address button
          Padding(
            padding: EdgeInsets.all(context.responsive.wp(5.3)),
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight(context),
              child: ElevatedButton(
                onPressed: _showAddAddressDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B9B87),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.responsive.wp(8)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Agregar nueva dirección',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModalOption({
    required BuildContext context,
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsive.wp(5.3),
          vertical: context.responsive.hp(2),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF2B475C),
              size: context.responsive.wp(6.4),
            ),
            SizedBox(width: context.responsive.wp(4.3)),
            Text(
              text,
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard({
    required BuildContext context,
    required String iconType,
    required String title,
    required String address,
    required bool isSelected,
    required VoidCallback onTap,
    required VoidCallback onMenuTap,
  }) {
    String iconPath = iconType == 'office'
        ? 'assets/profil/1.png'
        : 'assets/profil/2.png';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(context.responsive.wp(4.3)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B9B87) : const Color(0xFFE5E5E5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Image.asset(
              iconPath,
              width: context.responsive.wp(7.5),
              height: context.responsive.wp(7.5),
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  iconType == 'office' ? Icons.business : Icons.home,
                  size: context.responsive.wp(7.5),
                  color: const Color(0xFF5E8A75),
                );
              },
            ),
            SizedBox(width: context.responsive.wp(4)),
            // Title and address
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF5E8A75),
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(0.5)),
                  Text(
                    address,
                    style: TextStyle(
                      color: const Color(0xFF6B6B6B),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            // Selected checkmark
            if (isSelected)
              Icon(
                Icons.check,
                color: const Color(0xFF6B9B87),
                size: context.responsive.wp(6.4),
              ),
            if (isSelected) SizedBox(width: context.responsive.wp(2.1)),
            // Menu button
            IconButton(
              icon: Icon(
                Icons.more_vert,
                color: const Color(0xFF6B6B6B),
                size: context.responsive.wp(6.4),
              ),
              onPressed: onMenuTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
