import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() => _PersonalInformationPageState();
}

class _PersonalInformationPageState extends State<PersonalInformationPage> {
  final UserService _userService = UserService();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _repeatPasswordController = TextEditingController();

  // Original values for comparison
  String _originalName = '';
  String _originalLastName = '';
  String _originalEmail = '';
  String _originalPhone = '';
  String _originalBirthday = '';
  String _originalGender = '';

  // Current values
  String _birthday = '';
  String _gender = '';

  // Change tracking
  bool _nameChanged = false;
  bool _lastNameChanged = false;
  bool _emailChanged = false;
  bool _phoneChanged = false;
  bool _birthdayChanged = false;
  bool _genderChanged = false;
  bool _currentPasswordChanged = false;
  bool _newPasswordChanged = false;
  bool _repeatPasswordChanged = false;

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showRepeatPassword = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _setupListeners();
  }

  void _setupListeners() {
    _nameController.addListener(() {
      setState(() {
        _nameChanged = _nameController.text != _originalName;
      });
    });

    _lastNameController.addListener(() {
      setState(() {
        _lastNameChanged = _lastNameController.text != _originalLastName;
      });
    });

    _emailController.addListener(() {
      setState(() {
        _emailChanged = _emailController.text != _originalEmail;
      });
    });

    _phoneController.addListener(() {
      setState(() {
        _phoneChanged = _phoneController.text != _originalPhone;
      });
    });

    _currentPasswordController.addListener(() {
      setState(() {
        _currentPasswordChanged = _currentPasswordController.text.isNotEmpty;
      });
    });

    _newPasswordController.addListener(() {
      setState(() {
        _newPasswordChanged = _newPasswordController.text.isNotEmpty;
      });
    });

    _repeatPasswordController.addListener(() {
      setState(() {
        _repeatPasswordChanged = _repeatPasswordController.text.isNotEmpty;
      });
    });
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    UserModel? userData = await _userService.getCurrentUserData();

    if (userData != null) {
      setState(() {
        // Set controllers
        _nameController.text = userData.name;
        _lastNameController.text = userData.lastName;
        _emailController.text = userData.email;
        _phoneController.text = userData.phone;
        _birthday = userData.birthday;
        _gender = userData.gender;

        // Set original values
        _originalName = userData.name;
        _originalLastName = userData.lastName;
        _originalEmail = userData.email;
        _originalPhone = userData.phone;
        _originalBirthday = userData.birthday;
        _originalGender = userData.gender;

        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar datos del usuario'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateUserInfo() async {
    // Validate password fields if any password field is filled
    if (_currentPasswordController.text.isNotEmpty ||
        _newPasswordController.text.isNotEmpty ||
        _repeatPasswordController.text.isNotEmpty) {
      if (_currentPasswordController.text.isEmpty) {
        _showErrorSnackBar('Ingrese la contraseña actual');
        return;
      }
      if (_newPasswordController.text.isEmpty) {
        _showErrorSnackBar('Ingrese la nueva contraseña');
        return;
      }
      if (_repeatPasswordController.text.isEmpty) {
        _showErrorSnackBar('Repita la nueva contraseña');
        return;
      }
      if (_newPasswordController.text != _repeatPasswordController.text) {
        _showErrorSnackBar('Las contraseñas no coinciden');
        return;
      }
      if (_newPasswordController.text.length < 6) {
        _showErrorSnackBar('La contraseña debe tener al menos 6 caracteres');
        return;
      }
    }

    setState(() => _isLoading = true);

    bool hasUpdates = false;

    // Update profile information
    if (_nameChanged || _lastNameChanged || _phoneChanged || _birthdayChanged || _genderChanged) {
      Map<String, dynamic> result = await _userService.updateUserProfile(
        name: _nameChanged ? _nameController.text : null,
        lastName: _lastNameChanged ? _lastNameController.text : null,
        phone: _phoneChanged ? _phoneController.text : null,
        birthday: _birthdayChanged ? _birthday : null,
        gender: _genderChanged ? _gender : null,
      );

      if (!result['success']) {
        setState(() => _isLoading = false);
        _showErrorSnackBar(result['message']);
        return;
      }
      hasUpdates = true;
    }

    // Update password if needed
    if (_currentPasswordController.text.isNotEmpty) {
      Map<String, dynamic> result = await _userService.updatePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      if (!result['success']) {
        setState(() => _isLoading = false);
        _showErrorSnackBar(result['message']);
        return;
      }

      // Clear password fields
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _repeatPasswordController.clear();
      hasUpdates = true;
    }

    // Check if there were any updates
    if (!hasUpdates) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('No hay cambios para actualizar');
      return;
    }

    // Reload user data
    await _loadUserData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Información actualizada exitosamente'),
          backgroundColor: Color(0xFF6B9B87),
          duration: Duration(seconds: 1),
        ),
      );

      // Navigate back to profile page after successful update
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birthday.isNotEmpty
          ? _parseBirthday(_birthday)
          : DateTime(1997, 3, 25),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6B9B87),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      String formattedDate = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year.toString().substring(2)}';
      setState(() {
        _birthday = formattedDate;
        _birthdayChanged = _birthday != _originalBirthday;
      });
    }
  }

  DateTime _parseBirthday(String birthday) {
    try {
      List<String> parts = birthday.split('/');
      int day = int.parse(parts[0]);
      int month = int.parse(parts[1]);
      int year = int.parse(parts[2]);
      if (year < 100) year += 1900;
      return DateTime(year, month, day);
    } catch (e) {
      return DateTime(1997, 3, 25);
    }
  }

  void _showGenderPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Masculino'),
              onTap: () {
                setState(() {
                  _gender = 'Masculino';
                  _genderChanged = _gender != _originalGender;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Femenino'),
              onTap: () {
                setState(() {
                  _gender = 'Femenino';
                  _genderChanged = _gender != _originalGender;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Otro'),
              onTap: () {
                setState(() {
                  _gender = 'Otro';
                  _genderChanged = _gender != _originalGender;
                });
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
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
          'Información personal',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(20),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B9B87)))
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(context.responsive.wp(5.3)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: context.responsive.hp(1.3)),
                    // Perfil label
                    Text(
                      'Perfil',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Name field
                    _buildTextField(
                      context: context,
                      controller: _nameController,
                      hasChanged: _nameChanged,
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Last name field
                    _buildTextField(
                      context: context,
                      controller: _lastNameController,
                      hasChanged: _lastNameChanged,
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Email field (read-only)
                    _buildTextField(
                      context: context,
                      controller: _emailController,
                      hasChanged: false,
                      enabled: false,
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Phone field
                    _buildTextField(
                      context: context,
                      controller: _phoneController,
                      hasChanged: _phoneChanged,
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Date and Gender row
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateField(context),
                        ),
                        SizedBox(width: context.responsive.wp(4)),
                        Expanded(
                          child: _buildGenderField(context),
                        ),
                      ],
                    ),
                    SizedBox(height: context.responsive.hp(3.8)),
                    // Password change section
                    Text(
                      'Cambio de contraseña',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Current password
                    _buildPasswordField(
                      context: context,
                      hint: 'Contraseña actual',
                      controller: _currentPasswordController,
                      showPassword: _showCurrentPassword,
                      hasChanged: _currentPasswordChanged,
                      onToggle: () {
                        setState(() {
                          _showCurrentPassword = !_showCurrentPassword;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // New password
                    _buildPasswordField(
                      context: context,
                      hint: 'Nueva contraseña',
                      controller: _newPasswordController,
                      showPassword: _showNewPassword,
                      hasChanged: _newPasswordChanged,
                      onToggle: () {
                        setState(() {
                          _showNewPassword = !_showNewPassword;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(1.9)),
                    // Repeat password
                    _buildPasswordField(
                      context: context,
                      hint: 'Repite nueva contraseña',
                      controller: _repeatPasswordController,
                      showPassword: _showRepeatPassword,
                      hasChanged: _repeatPasswordChanged,
                      onToggle: () {
                        setState(() {
                          _showRepeatPassword = !_showRepeatPassword;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(5)),
                    // Update button
                    SizedBox(
                      width: double.infinity,
                      height: AppSizes.buttonHeight(context),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _updateUserInfo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B9B87),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(context.responsive.wp(8)),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Actualizar información personal',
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
            ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required bool hasChanged,
    bool enabled = true,
    TextInputType? keyboardType,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.responsive.wp(4.3),
            vertical: context.responsive.hp(0.5),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
          ),
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            style: TextStyle(
              color: enabled ? const Color(0xFF2B475C) : const Color(0xFFB0B0B0),
              fontSize: context.responsive.sp(16),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(
                top: context.responsive.hp(1.5),
                bottom: context.responsive.hp(1.5),
                right: context.responsive.wp(0.5),
              ),
            ),
          ),
        ),
        Positioned(
          top: context.responsive.hp(-0.25),
          right: context.responsive.wp(-0.5),
          child: Container(
            width: context.responsive.wp(1.6),
            height: context.responsive.wp(1.6),
            decoration: BoxDecoration(
              color: hasChanged ? const Color(0xFF6B9B87) : Colors.black,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _selectDate,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.responsive.wp(4.3),
              vertical: context.responsive.hp(2),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
            ),
            child: Row(
              children: [
                Text(
                  _birthday.isEmpty ? '25/03/97' : _birthday,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: context.responsive.wp(2.1)),
                Icon(
                  Icons.calendar_today,
                  color: const Color(0xFF6B6B6B),
                  size: context.responsive.wp(4.8),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: context.responsive.hp(-0.25),
          right: context.responsive.wp(-0.5),
          child: Container(
            width: context.responsive.wp(1.6),
            height: context.responsive.wp(1.6),
            decoration: BoxDecoration(
              color: _birthdayChanged ? const Color(0xFF6B9B87) : Colors.black,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderField(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _showGenderPicker,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.responsive.wp(4.3),
              vertical: context.responsive.hp(2),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _gender.isEmpty ? 'Masculino' : _gender,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: const Color(0xFF6B6B6B),
                  size: context.responsive.wp(6.4),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: context.responsive.hp(-0.25),
          right: context.responsive.wp(-0.5),
          child: Container(
            width: context.responsive.wp(1.6),
            height: context.responsive.wp(1.6),
            decoration: BoxDecoration(
              color: _genderChanged ? const Color(0xFF6B9B87) : Colors.black,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required BuildContext context,
    required String hint,
    required TextEditingController controller,
    required bool showPassword,
    required bool hasChanged,
    required VoidCallback onToggle,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.responsive.wp(4.3),
            vertical: context.responsive.hp(0.5),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  obscureText: !showPassword,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: const Color(0xFFB0B0B0),
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(
                      top: context.responsive.hp(1.5),
                      bottom: context.responsive.hp(1.5),
                      right: context.responsive.wp(0.5),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  showPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: const Color(0xFF6B6B6B),
                  size: context.responsive.wp(5.3),
                ),
                onPressed: onToggle,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
        Positioned(
          top: context.responsive.hp(-0.25),
          right: context.responsive.wp(-0.5),
          child: Container(
            width: context.responsive.wp(1.6),
            height: context.responsive.wp(1.6),
            decoration: BoxDecoration(
              color: hasChanged ? const Color(0xFF6B9B87) : Colors.black,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
