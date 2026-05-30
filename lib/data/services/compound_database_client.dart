import 'dart:convert';
import 'package:http/http.dart' as http;

class CompoundDatabaseClient {
  // PubChem REST API to fetch compound summary
  Future<Map<String, dynamic>?> fetchCompoundData(String compoundName) async {
    final url = 'https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/$compoundName/property/MolecularFormula,MolecularWeight,IsomericSMILES/JSON';
    
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final properties = body['PropertyTable']['Properties'][0];
        
        return {
          'cid': properties['CID'].toString(),
          'formula': properties['MolecularFormula'],
          'weight': properties['MolecularWeight'].toString(),
          'smiles': properties['IsomericSMILES'],
        };
      }
      return null;
    } catch (e) {
      print("Error fetching compound from PubChem: \$e");
      return null;
    }
  }
}
