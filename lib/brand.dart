import 'package:flutter/material.dart';

/// Seaview Hotel colours.
const brandBrown = Color(0xFF3B2418);
const brandCream = Color(0xFFF2E8DA);
const brandBlue = Color(0xFF8EC5FF);

/// The rounded white text field used on every form.
InputDecoration brandInput(String label, IconData icon, {Widget? suffix}) =>
    InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );

/// The brown app bar used on every page.
AppBar brandAppBar(String title, {List<Widget>? actions}) => AppBar(
  title: Text(title),
  backgroundColor: brandBrown,
  foregroundColor: brandCream,
  actions: actions,
);
