import 'package:flutter_test/flutter_test.dart';
import 'package:pr6/auth/auth_models.dart';

void main() {
  test('role names are mapped from the API', () {
    expect(roleFromJson('ADMIN'), Role.admin);
    expect(roleFromJson('LIBRARIAN'), Role.librarian);
    expect(roleFromJson('unknown'), Role.reader);
  });

  test('role hierarchy protects catalog actions', () {
    expect(Role.reader.level, 0);
    expect(Role.librarian.level, 1);
    expect(Role.admin.level, 2);
    expect(Role.reader.level < Role.librarian.level, isTrue);
    expect(Role.librarian.level < Role.admin.level, isTrue);
  });
}
