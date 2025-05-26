// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../utils/ColorsSys.dart';

class CustomDropdownField extends StatefulWidget {
  final String? label;
  final List<String> items;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final bool addBottomSpace;
  final bool useBlueBorder;
  final TextEditingController? controller;

  const CustomDropdownField({
    super.key,
    this.label,
    this.hintText,
    required this.items,
    this.onChanged,
    this.addBottomSpace = true,
    this.useBlueBorder = false,
    this.controller,
  });

  @override
  _CustomDropdownFieldState createState() => _CustomDropdownFieldState();
}

class _CustomDropdownFieldState extends State<CustomDropdownField> {
  String? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.controller?.text.isNotEmpty == true
        ? widget.controller!.text
        : null;
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    Color borderColor =
        widget.useBlueBorder ? ColorSys.primary : Color(0xFFD9D9D9);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Container(
            margin: EdgeInsets.only(left: screenWidth * 0.03),
            child: Text(
              widget.label!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: ColorSys.colorBlue1000, fontWeight: FontWeight.bold),
            ),
          ),
        if (widget.label != null) SizedBox(height: screenHeight * 0.01),
        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            hint: Align(
              alignment: Alignment.centerLeft, // Align hint text to the left
              child: Text(
                widget.hintText ?? "Select an option",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Color(0xFFD9D9D9),
                    ),
              ),
            ),
            value: _selectedItem,
            items: widget.items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Align(
                  alignment: Alignment
                      .centerLeft, // Align selected item text to the left
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedItem = newValue;
                });
                if (widget.controller != null) {
                  widget.controller!.text = newValue;
                }
                if (widget.onChanged != null) {
                  widget.onChanged!(newValue);
                }
              }
            },
            dropdownStyleData: DropdownStyleData(
              maxHeight: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
              ),
              elevation: 1,
              offset: Offset(0, 0),
            ),
            buttonStyleData: ButtonStyleData(
              height: 50,
              padding: EdgeInsets.only(
                  right: 16),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor, width: 1),
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
              ),
            ),
            iconStyleData: IconStyleData(
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: ColorSys.colorBlue1000),
            ),
            menuItemStyleData: MenuItemStyleData(
              padding: EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
            ),
          ),
        ),
        if (widget.addBottomSpace) SizedBox(height: screenHeight * 0.018),
      ],
    );
  }
}
