import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreUtils {
  static DateTime parseTimestamp(dynamic value, {DateTime? fallback}) =>
      value is Timestamp ? value.toDate() : (fallback ?? DateTime.now());

  static DateTime? parseTimestampNullable(dynamic value) =>
      value is Timestamp ? value.toDate() : null;
}
