import '../models/medulloblastoma_subtype.dart';
import '../models/natural_compound.dart';
import '../models/in_silico_simulation_result.dart';

abstract class DataRepository {
  Future<void> init({bool isTest = false});
  
  // Subtypes
  Future<List<MedulloblastomaSubtype>> getSubtypes();
  Future<void> saveSubtype(MedulloblastomaSubtype subtype);

  // Compounds
  Future<List<NaturalCompound>> getCompounds();
  Future<void> saveCompound(NaturalCompound compound);

  // Simulations
  Future<List<InSilicoSimulationResult>> getSimulationResults();
  Future<void> saveSimulationResult(InSilicoSimulationResult result);
}
