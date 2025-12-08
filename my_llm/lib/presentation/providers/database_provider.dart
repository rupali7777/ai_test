import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/local/app_database.dart';

part 'database_provider.g.dart';

@riverpod
AppDatabase appDatabase(ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
}
