import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as paths;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:style_ts/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'SQLite retains the account, category and image after a reopen',
    () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await Directory.systemTemp.createTemp('style_ts_test_');
      addTearDown(() => directory.delete(recursive: true));
      final dbPath = paths.join(directory.path, 'styles.db');
      final image = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      );
      final first = await AppDatabase.open(dbPath);
      try {
        final user = await first.register('persistence@test.com', 'secret1');
        await first.setAesthetic(user.id, 'rock_punk');
        await first.addOutfit(
          userId: user.id,
          category: 'rock_punk',
          title: 'Friday fit',
          notes: 'Denim and boots',
          image: image,
        );
      } finally {
        await first.close();
      }

      final reopened = await AppDatabase.open(dbPath);
      try {
        final user = await reopened.login('persistence@test.com', 'secret1');
        expect(user.aesthetic, 'rock_punk');
        final outfits = await reopened.outfits(
          user.id,
          category: user.aesthetic,
        );
        expect(outfits.single.title, 'Friday fit');
        expect(outfits.single.notes, 'Denim and boots');
        expect(outfits.single.image, image);
      } finally {
        await reopened.close();
      }
    },
  );
}
