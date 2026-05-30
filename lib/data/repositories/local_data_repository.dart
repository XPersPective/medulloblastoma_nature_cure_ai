import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../../domain/models/medulloblastoma_subtype.dart';
import '../../domain/models/natural_compound.dart';
import '../../domain/models/in_silico_simulation_result.dart';
import '../../domain/repositories/data_repository.dart';

class LocalDataRepository implements DataRepository {
  Database? _db;

  @override
  Future<void> init({bool isTest = false}) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    final dbPath = await getDatabasesPath();
    final path = isTest ? inMemoryDatabasePath : join(dbPath, 'medullo_ai_lab.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('CREATE TABLE subtypes (id TEXT PRIMARY KEY, data TEXT)');
        await db.execute('CREATE TABLE compounds (id TEXT PRIMARY KEY, data TEXT)');
        await db.execute('CREATE TABLE simulations (id TEXT PRIMARY KEY, data TEXT)');
      },
    );

    await _seedMockData();
  }

  Future<void> _seedMockData() async {
    final subtypes = await getSubtypes();
    if (subtypes.isEmpty) {
      final wnt = MedulloblastomaSubtype(id: const Uuid().v4(), name: 'WNT', category: SubtypeCategory.wnt, description: 'Best prognosis, driven by WNT signaling pathway mutations.', cellularMechanisms: ['CTNNB1', 'APC']);
      final shh = MedulloblastomaSubtype(id: const Uuid().v4(), name: 'SHH', category: SubtypeCategory.shh, description: 'Sonic Hedgehog driven, affects infants and adults.', cellularMechanisms: ['PTCH1', 'SMO', 'SUFU']);
      final group3 = MedulloblastomaSubtype(id: const Uuid().v4(), name: 'Group 3', category: SubtypeCategory.group3, description: 'Worst prognosis, high rate of metastasis, MYC amplification.', cellularMechanisms: ['MYC']);
      final group4 = MedulloblastomaSubtype(id: const Uuid().v4(), name: 'Group 4', category: SubtypeCategory.group4, description: 'Most common subtype, intermediate prognosis.', cellularMechanisms: ['PRDM6', 'KDM6A']);

      await saveSubtype(wnt);
      await saveSubtype(shh);
      await saveSubtype(group3);
      await saveSubtype(group4);
    }

    final compounds = await getCompounds();
    if (compounds.isEmpty) {
      final curcumin = NaturalCompound(
        id: const Uuid().v4(),
        name: 'Curcumin (Turmeric Extract)',
        pubChemCid: '969516',
        source: 'Ayurveda',
        description: 'Known anti-inflammatory and antioxidant properties.',
        knownTargets: ['STAT3', 'NF-kB', 'SHH'],
        molecularFormula: 'C21H20O6',
      );
      final artemisinin = NaturalCompound(
        id: const Uuid().v4(),
        name: 'Artemisinin (Sweet Wormwood)',
        pubChemCid: '68827',
        source: 'TCM (Traditional Chinese Medicine)',
        description: 'Used traditionally for malaria, shows anti-cancer properties.',
        knownTargets: ['WNT', 'Oxidative Stress'],
        molecularFormula: 'C15H22O5',
      );
      final quercetin = NaturalCompound(
        id: const Uuid().v4(),
        name: 'Quercetin',
        pubChemCid: '5280343',
        source: 'Apples, Onions',
        description: 'Potent antioxidant and kinase inhibitor.',
        knownTargets: ['PI3K', 'AKT', 'mTOR'],
        molecularFormula: 'C15H10O7',
      );
      final egcg = NaturalCompound(
        id: const Uuid().v4(),
        name: 'Epigallocatechin gallate (EGCG)',
        pubChemCid: '65064',
        source: 'Green Tea',
        description: 'Major polyphenol with strong anti-tumor activity.',
        knownTargets: ['WNT', 'Beta-catenin'],
        molecularFormula: 'C22H18O11',
      );
      await saveCompound(curcumin);
      await saveCompound(artemisinin);
      await saveCompound(quercetin);
      await saveCompound(egcg);
    }
  }

  @override
  Future<List<NaturalCompound>> getCompounds() async {
    final List<Map<String, dynamic>> maps = await _db!.query('compounds');
    return maps.map((e) => NaturalCompound.fromJson(jsonDecode(e['data']))).toList();
  }

  @override
  Future<List<InSilicoSimulationResult>> getSimulationResults() async {
    final List<Map<String, dynamic>> maps = await _db!.query('simulations');
    return maps.map((e) => InSilicoSimulationResult.fromJson(jsonDecode(e['data']))).toList();
  }

  @override
  Future<List<MedulloblastomaSubtype>> getSubtypes() async {
    final List<Map<String, dynamic>> maps = await _db!.query('subtypes');
    return maps.map((e) => MedulloblastomaSubtype.fromJson(jsonDecode(e['data']))).toList();
  }

  @override
  Future<void> saveCompound(NaturalCompound compound) async {
    await _db!.insert('compounds', {'id': compound.id, 'data': jsonEncode(compound.toJson())}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> saveSimulationResult(InSilicoSimulationResult result) async {
    await _db!.insert('simulations', {'id': result.id, 'data': jsonEncode(result.toJson())}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> saveSubtype(MedulloblastomaSubtype subtype) async {
    await _db!.insert('subtypes', {'id': subtype.id, 'data': jsonEncode(subtype.toJson())}, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
