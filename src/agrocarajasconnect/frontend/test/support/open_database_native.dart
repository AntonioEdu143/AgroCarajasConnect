import 'package:agrocarajas_connect_web/data/local/local_database.dart';
import 'package:drift/native.dart';

LocalDatabase openTestDatabase() => LocalDatabase(NativeDatabase.memory());
