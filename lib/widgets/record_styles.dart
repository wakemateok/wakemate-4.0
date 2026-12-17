import 'package:flutter/material.dart';

abstract final class RecordStyles {
  static const primary = Color(0xFF24534E);
  static const accent = Color(0xFF146C60);
  static const hint = TextStyle(
    fontSize: 16,
    height: 1.45,
    color: Color(0xFF425B60),
  );
  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  static final save = ElevatedButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: Colors.white,
    minimumSize: const Size(0, 52),
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    elevation: 0,
    shape: _shape,
  );

  static final filled = FilledButton.styleFrom(
    backgroundColor: primary,
    minimumSize: const Size(0, 48),
    shape: _shape,
  );

  static final outlined = OutlinedButton.styleFrom(
    foregroundColor: primary,
    minimumSize: const Size(0, 48),
    shape: _shape,
    side: BorderSide(color: primary),
  );
}
