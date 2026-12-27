import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashu_saarthi/main.dart';

class FakeRepository implements PashuRepository {
  @override
  List<Cow> getCows() => const [Cow(id: 'test-cow', name: 'Test Gauri',
    breed: 'Demo', collar: 'TEST-01', activity: .5, age: 'test sample')];
  @override
  List<AlertItem> getAlerts() => const [];
  @override
  Future<void> collectSample() async {}
}

void main() {
  testWidgets('home shows repository data and simulated banner', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(FakeRepository())],
      child: const PashuSaathiApp(),
    ));
    expect(find.text('Farm overview'), findsOneWidget);
    expect(find.text('Test Gauri'), findsOneWidget);
    expect(find.textContaining('SIMULATED DATA'), findsOneWidget);
  });
}
