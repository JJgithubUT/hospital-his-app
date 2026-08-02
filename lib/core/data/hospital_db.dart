import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

/// URL de la Realtime Database.
///
/// `firebase_options.dart` fue generado antes de crear la BD, así que no trae
/// `databaseURL`. Este es el único lugar que hay que tocar si la base se crea
/// en otra región (p. ej. `https://<id>-default-rtdb.europe-west1.firebasedatabase.app`).
const kDatabaseUrl = 'https://hospitalapp-59746-default-rtdb.firebaseio.com/';

/// Punto único de acceso a los nodos. Ver `firebase/MODELO-DATOS.md`.
class HospitalDb {
  const HospitalDb._();

  static FirebaseDatabase get instance =>
      FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: kDatabaseUrl);

  static DatabaseReference get usuarios => instance.ref('usuarios');
  static DatabaseReference get pacientes => instance.ref('pacientes');
  static DatabaseReference get inventario => instance.ref('inventario');
  static DatabaseReference get ordenes => instance.ref('ordenes');
  static DatabaseReference get alertas => instance.ref('alertas');
  static DatabaseReference get umbrales => instance.ref('config/umbrales');

  static DatabaseReference historialDe(String pacienteId) =>
      instance.ref('signosHistorial/$pacienteId');
}

// ── Helpers de parseo ─────────────────────────────────────────────────────────
// RTDB entrega `Map<Object?, Object?>`, nunca `Map<String, dynamic>`.

Map<String, dynamic> asMap(Object? value) {
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return const {};
}

/// Convierte el hijo de un snapshot (`{id: {...}}`) en una lista tipada.
List<T> mapChildren<T>(Object? value, T Function(String id, Map<String, dynamic> data) build) {
  final root = asMap(value);
  final out = <T>[];
  root.forEach((id, raw) {
    if (raw is Map) out.add(build(id, asMap(raw)));
  });
  return out;
}

List<String> asStringList(Object? value) {
  if (value is List) return value.whereType<Object>().map((e) => e.toString()).toList();
  if (value is Map) return value.values.whereType<Object>().map((e) => e.toString()).toList();
  return const [];
}

int asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

double asDouble(Object? value, [double fallback = 0]) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? fallback;

DateTime asDate(Object? value) {
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.tryParse('$value') ?? DateTime.now();
}

/// Formato usado para escribir fechas: ISO local sin zona, legible en la consola.
String isoNow() => DateTime.now().toIso8601String().split('.').first;
