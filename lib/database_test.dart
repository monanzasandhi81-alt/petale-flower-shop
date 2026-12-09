import 'database_helper.dart';

Future<void> testDatabase() async {
  final db = await DatabaseHelper.instance.database;

  print("DATABASE CREATED SUCCESSFULLY");
  print(db.path);
}