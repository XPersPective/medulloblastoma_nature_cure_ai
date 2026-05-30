import 'package:flutter_test/flutter_test.dart';
import 'package:medulloblastoma_nature_cure_ai/data/repositories/local_data_repository.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/medulloblastoma_subtype.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/natural_compound.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late LocalDataRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    repository = LocalDataRepository();
    // Use in-memory database for testing
    // Note: To test purely in memory, we would need to pass path to repo, but for now we'll just test the mock logic if it initializes.
  });

  test('Repository initializes and seeds 4 subtypes', () async {
    await repository.init(isTest: true);
    final subtypes = await repository.getSubtypes();
    
    expect(subtypes.length, 4);
    expect(subtypes.any((s) => s.name == 'WNT'), true);
    expect(subtypes.any((s) => s.name == 'SHH'), true);
    expect(subtypes.any((s) => s.name == 'Group 3'), true);
    expect(subtypes.any((s) => s.name == 'Group 4'), true);
  });

  test('Repository initializes and seeds at least 4 compounds', () async {
    await repository.init(isTest: true);
    final compounds = await repository.getCompounds();
    
    expect(compounds.length, greaterThanOrEqualTo(4));
    expect(compounds.any((c) => c.name.contains('Curcumin')), true);
    expect(compounds.any((c) => c.name.contains('Artemisinin')), true);
  });
}
