import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medulloblastoma_nature_cure_ai/main.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/repositories/data_repository.dart';
import 'package:medulloblastoma_nature_cure_ai/data/repositories/local_data_repository.dart';

void main() {
  testWidgets('App boots, taps dropdowns, and runs mechanism-first simulation', (WidgetTester tester) async {
    // 1. Initialize Memory DB repo
    final repo = LocalDataRepository();
    await repo.init(isTest: true);

    // 2. Pump App
    await tester.pumpWidget(MedulloblastomaAiLabApp(dataRepository: repo));
    await tester.pump(const Duration(seconds: 1)); // Wait for fonts and initial theme Future

    // Ensure AppShell is present
    expect(find.byType(NavigationBar), findsOneWidget);

    // 3. Navigate to Simulation Panel (Index 1)
    await tester.tap(find.byIcon(Icons.science));
    await tester.pump(const Duration(seconds: 1));

    // Wait for the repo futures (getSubtypes)
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 4. Find the Subtype Dropdown and select 'SHH'
    // The dropdown might show "Select Subtype Mechanism" based on localization
    final subtypeDropdown = find.byType(DropdownButtonFormField<String>).first;
    expect(subtypeDropdown, findsOneWidget);
    await tester.tap(subtypeDropdown);
    await tester.pumpAndSettle();

    // Select SHH
    await tester.tap(find.text('SHH').last);
    await tester.pumpAndSettle();

    // Verify mechanism text appears (PTCH1, SMO)
    expect(find.textContaining('Mechanism:'), findsOneWidget);

    // 5. Tap "Run Real-Time Discovery"
    final researchButton = find.byIcon(Icons.travel_explore);
    expect(researchButton, findsOneWidget);
    await tester.tap(researchButton);
    
    // It has a 2 second simulated delay, let's wait
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // 6. Select Compound from discovered compounds (Cyclopamine)
    final compoundDropdown = find.byType(DropdownButtonFormField<String>).last;
    expect(compoundDropdown, findsOneWidget);
    await tester.tap(compoundDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Cyclopamine').last);
    await tester.pumpAndSettle();

    // 7. Tap "Run Simulation"
    final simButton = find.byIcon(Icons.biotech);
    expect(simButton, findsOneWidget);
    await tester.tap(simButton);

    // Wait for simulation to finish
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // 8. Verify Protocol & Risk Assessment results
    expect(find.textContaining('Protocol'), findsWidgets);
    expect(find.textContaining('Efficacy'), findsWidgets);
  });
}
