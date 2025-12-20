import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class PickupScheduleWidget extends StatefulWidget {
  const PickupScheduleWidget({super.key});

  @override
  State<PickupScheduleWidget> createState() => _PickupScheduleWidgetState();
}

class _PickupScheduleWidgetState extends State<PickupScheduleWidget> {
  String _selectedOption = 'Lo antes posible';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  String _getFormattedDate() {
    final now = DateTime.now();
    final difference = _selectedDate.difference(now).inDays;

    // Format without locale to avoid initialization errors
    final months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
                    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    final month = months[_selectedDate.month - 1];

    if (difference == 0) {
      return 'Hoy, ${_selectedDate.day} $month, ${_selectedDate.year}';
    } else if (difference == 1) {
      return 'Mañana, ${_selectedDate.day} $month, ${_selectedDate.year}';
    } else {
      return '${_selectedDate.day} $month, ${_selectedDate.year}';
    }
  }

  String _getFormattedTime() {
    final hour = _selectedTime.hour;
    final minute = _selectedTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  Future<void> _showDatePicker() async {
    final now = DateTime.now();
    final maxDate = now.add(const Duration(days: 3));

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: maxDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5E8A75),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2B475C),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedOption = 'Programar';
      });
    }
  }

  Future<void> _showTimePicker() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5E8A75),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2B475C),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _selectedOption = 'Programar';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cuando quieres retirar tu pedido?',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: context.responsive.wp(3.2)),

        // Lo antes posible option
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Lo antes posible',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(14),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedOption = 'Lo antes posible';
                });
              },
              child: Container(
                width: AppSizes.iconMedium(context),
                height: AppSizes.iconMedium(context),
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: _selectedOption == 'Lo antes posible'
                        ? const Color(0xFF5E8A75)
                        : const Color(0xFFE0E0E0),
                    width: 2,
                  ),
                  color: _selectedOption == 'Lo antes posible'
                      ? const Color(0xFF5E8A75)
                      : Colors.white,
                ),
                child: _selectedOption == 'Lo antes posible'
                    ? Icon(
                        Icons.check,
                        size: context.responsive.wp(3.7),
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ],
        ),

        SizedBox(height: AppSizes.spacingMedium(context)),

        // Programar option
        Text(
          'Programar',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: context.responsive.wp(3.2)),

        // Date and Time selectors with checkbox
        Row(
          children: [
            // Date selector
            Expanded(
              child: GestureDetector(
                onTap: _showDatePicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _getFormattedDate(),
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: const Color(0xFF2B475C),
                        size: AppSizes.iconMedium(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(width: context.responsive.wp(3.2)),

            // Time selector
            GestureDetector(
              onTap: _showTimePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: Row(
                  children: [
                    Text(
                      _getFormattedTime(),
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(12),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(width: AppSizes.spacingSmall(context)),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: const Color(0xFF2B475C),
                      size: AppSizes.iconMedium(context),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(width: context.responsive.wp(3.2)),

            // Checkbox for Programar
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedOption = 'Programar';
                });
              },
              child: Container(
                width: AppSizes.iconMedium(context),
                height: AppSizes.iconMedium(context),
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: _selectedOption == 'Programar'
                        ? const Color(0xFF5E8A75)
                        : const Color(0xFFE0E0E0),
                    width: 2,
                  ),
                  color: _selectedOption == 'Programar'
                      ? const Color(0xFF5E8A75)
                      : Colors.white,
                ),
                child: _selectedOption == 'Programar'
                    ? Icon(
                        Icons.check,
                        size: context.responsive.wp(3.7),
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
