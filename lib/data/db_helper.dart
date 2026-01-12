import 'package:flutter_login_signup_sqflite_app/model/user_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';

class DbHelper {
  static Database? _db;

  static const String databaseName = "login.db";
  static const int databaseVersion = 1;
  static const String tableUser = 'user';

  static const String columnUserId = 'user_id';
  static const String columnUserName = 'user_name';
  static const String columnEmail = 'email';
  static const String columnPassword = 'password';

  Future<Database?> get db async {
    if (_db != null) {
      return _db;
    }
    _db = await initDb();
    return _db;
  }

  initDb() async {
    if (!kIsWeb && (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    io.Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, databaseName);
    var db = await openDatabase(path, version: databaseVersion, onCreate: _onCreate);
    return db;
  }

  _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUser (
        $columnUserId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnUserName TEXT NOT NULL,
        $columnEmail TEXT NOT NULL,
        $columnPassword TEXT NOT NULL
      )
    ''');
  }

  Future<UserModel> saveUser(UserModel user) async {
    var dbClient = await db;
    user.userId = await dbClient!.insert(tableUser, user.toMap());
    return user;
  }

  Future<UserModel?> getLoginUser(String userName, String password) async {
    var dbClient = await db;
    var res = await dbClient!.rawQuery(
        'SELECT * FROM $tableUser WHERE $columnUserName = ? AND $columnPassword = ?',
        [userName, password]);

    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }

    return null;
  }

  Future<UserModel?> getUserByUserName(String userName) async {
    var dbClient = await db;
    var res = await dbClient!
        .rawQuery('SELECT * FROM $tableUser WHERE $columnUserName = ?', [userName]);

    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }

    return null;
  }
}
