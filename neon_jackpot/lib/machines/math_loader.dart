import 'package:flutter/foundation.dart';

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../slot_engine/slot_engine.dart';
import 'machine_catalog.dart';

/// Carga la configuración matemática de una máquina desde sus assets.
/// Devuelve null si la máquina aún no tiene matemática (etapa 3).
final slotConfigProvider = FutureProvider.family<SlotConfig?, String>((ref, id) async {
  final info = MachineCatalog.byId(id);
  try {
    final raw = await rootBundle.loadString(info.mathAsset);
    return SlotConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } on FlutterError {
    return null; // asset inexistente
  }
});
