import 'package:flutter_test/flutter_test.dart';
import 'package:money_watcher/services/backup_service.dart';

void main() {
  test('empty or whitespace-only backup is rejected', () {
    expect(BackupParseResult.parse('').failure, BackupImportFailure.emptyFile);
    expect(BackupParseResult.parse('   \n').failure, BackupImportFailure.emptyFile);
  });

  test('invalid JSON is rejected', () {
    expect(BackupParseResult.parse('{').failure, BackupImportFailure.invalidJson);
    expect(BackupParseResult.parse('not json').failure, BackupImportFailure.invalidJson);
  });

  test('JSON that is not an object is rejected', () {
    expect(BackupParseResult.parse('[]').failure, BackupImportFailure.invalidJson);
    expect(BackupParseResult.parse('42').failure, BackupImportFailure.invalidJson);
  });

  test('object that is not a Money Watcher backup is rejected', () {
    expect(BackupParseResult.parse('{"foo":1}').failure, BackupImportFailure.notOurBackup);
    expect(BackupParseResult.parse('{"app":"other_app"}').failure, BackupImportFailure.notOurBackup);
  });

  test('valid export-shaped backup parses', () {
    const json = '{"app":"money_watcher","version":"1.0.0","createdAt":"2020-01-01T00:00:00.000",'
        '"settings":{"themeMode":"dark","localeCode":"ar"},'
        '"data":{"accounts":[],"transactions":[],"debtRecords":[]}}';
    final r = BackupParseResult.parse(json);
    expect(r.isSuccess, isTrue);
    expect(r.data!.accounts, isEmpty);
    expect(r.data!.transactions, isEmpty);
    expect(r.data!.debtRecords, isEmpty);
  });
}
