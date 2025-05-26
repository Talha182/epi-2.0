import 'package:flutter/material.dart';
import '../utils/ColorsSys.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool isPassword;
  final bool addBottomSpace;
  final bool useBlueBorder;
  final TextInputType? textInputType;

  const CustomTextField({
    super.key,
    this.label,
    required this.hintText,
    this.onChanged,
    this.isPassword = false,
    this.addBottomSpace = true,
    this.useBlueBorder = false,
    this.controller,
    this.textInputType
  });

  @override
  // ignore: library_private_types_in_public_api
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    Color borderColor =
        widget.useBlueBorder ? ColorSys.colorBlue1000 : Color(0xFFD9D9D9);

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
        if (widget.label != null) SizedBox(height: screenHeight * 0.008),
        TextField(
          controller: widget.controller,
          keyboardType: widget.textInputType,
          onChanged: widget.onChanged,
          obscureText: widget.isPassword ? _obscureText : false,
          style:  Theme.of(context).textTheme.bodySmall,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Color(0xFFD9D9D9),
                ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color:  ColorSys.colorBlue1000, width: 1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: borderColor),
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: ColorSys.colorBlue1000,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,
          ),
        ),
        if (widget.addBottomSpace) SizedBox(height: screenHeight * 0.018),
      ],
    );
  }
}
