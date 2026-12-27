import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

void main() => runApp(const ProviderScope(child: PashuSaathiApp()));

const forest = Color(0xFF174A35);
const leaf = Color(0xFF26724E);
const lime = Color(0xFFDDF28B);
const canvas = Color(0xFFF5F4EC);
const ink = Color(0xFF1C2C23);

@immutable
class Cow {
  const Cow({required this.id, required this.name, required this.breed,
    required this.collar, required this.activity, required this.age});
  final String id;
  final String name;
  final String breed;
  final String collar;
  final double activity;
  final String age;
}

@immutable
class AlertItem {
  const AlertItem({required this.id, required this.cowId, required this.title,
    required this.detail, required this.window, this.acknowledged = false});
  final String id;
  final String cowId;
  final String title;
  final String detail;
  final String window;
  final bool acknowledged;

  AlertItem copyWith({bool? acknowledged}) => AlertItem(
    id: id, cowId: cowId, title: title, detail: detail, window: window,
    acknowledged: acknowledged ?? this.acknowledged,
  );
}

/// Screens depend on this boundary; replace its implementation for real data.
abstract interface class PashuRepository {
  List<Cow> getCows();
  List<AlertItem> getAlerts();
  Future<void> collectSample();
}

/// All values from this repository are illustrative and simulated.
class DemoRepository implements PashuRepository {
  static const cows = <Cow>[
    Cow(id: 'cow-001', name: 'Gauri', breed: 'Gir', collar: 'COLLAR-014',
      activity: .62, age: 'Sample reading · 18 min ago'),
    Cow(id: 'cow-002', name: 'Moti', breed: 'Sahiwal', collar: 'COLLAR-021',
      activity: .48, age: 'Sample reading · 31 min ago'),
  ];
  static const alerts = <AlertItem>[
    AlertItem(
      id: 'demo-alert-1', cowId: 'cow-001',
      title: 'Unusual inactivity pattern',
      detail: 'A simulated activity pattern is below this cow’s illustrative '
        'range. This is not a diagnosis. Check the animal and contact a '
        'veterinarian if you have concerns.',
      window: 'Sample observation window · last 6 hours',
    ),
  ];

  @override
  List<Cow> getCows() => List.unmodifiable(cows);
  @override
  List<AlertItem> getAlerts() => List.unmodifiable(alerts);
  @override
  Future<void> collectSample() async =>
      Future<void>.delayed(const Duration(milliseconds: 900));
}

final repositoryProvider = Provider<PashuRepository>((ref) => DemoRepository());
final cowsProvider = Provider<List<Cow>>((ref) => ref.watch(repositoryProvider).getCows());
final alertsProvider = StateProvider<List<AlertItem>>(
  (ref) => ref.watch(repositoryProvider).getAlerts(),
);
final collectionProvider = StateNotifierProvider<CollectionController, CollectionState>(
  (ref) => CollectionController(ref.watch(repositoryProvider)),
);

@immutable
class CollectionState {
  const CollectionState({this.running = false, this.complete = false});
  final bool running;
  final bool complete;
}

class CollectionController extends StateNotifier<CollectionState> {
  CollectionController(this.repository) : super(const CollectionState());
  final PashuRepository repository;

  Future<void> collect() async {
    if (state.running) return;
    state = const CollectionState(running: true);
    await repository.collectSample();
    state = const CollectionState(complete: true);
  }
  void reset() => state = const CollectionState();
}


@immutable
class FeaturePlan {
  const FeaturePlan({required this.id, required this.name, required this.subtitle,
    required this.summary, required this.stage, required this.icon,
    required this.dependencies, required this.caution});
  final String id;
  final String name;
  final String subtitle;
  final String summary;
  final String stage;
  final IconData icon;
  final String dependencies;
  final String caution;
}

/// Product roadmap only. These modules are not active in the v0.1 prototype.
const featurePlans = <FeaturePlan>[
  FeaturePlan(id: 'pashu-twin', name: 'PashuTwin', subtitle: 'Individual animal digital twin',
    summary: 'Build an individual history and baseline from a cow’s collected readings and farm records.',
    stage: 'Planned', icon: Icons.auto_awesome_outlined,
    dependencies: 'Reliable per-cow history, collar assignment history, sufficient data coverage.',
    caution: 'A baseline is a comparison aid, not a statement that an animal is healthy.'),
  FeaturePlan(id: 'pashu-sense', name: 'PashuSense AI', subtitle: 'Multi-sensor intelligence',
    summary: 'Combine activity, rumination-related vibration, collar-contact temperature and optional location signals.',
    stage: 'Research required', icon: Icons.sensors_outlined,
    dependencies: 'Validated sensor windows, labelled data, model evaluation and backend outputs.',
    caution: 'Experimental signals must be labelled and must not be presented as diagnosis.'),
  FeaturePlan(id: 'pashu-heat', name: 'PashuHeat', subtitle: 'Estrus and breeding insights',
    summary: 'Explore possible cycle-related patterns and help organize breeding observations and records.',
    stage: 'Research required', icon: Icons.favorite_border,
    dependencies: 'Longitudinal data, baseline warm-up, farm records and expert-reviewed validation.',
    caution: 'Never state that heat is confirmed; show possible indication and data limits.'),
  FeaturePlan(id: 'pashu-voice', name: 'PashuVoice', subtitle: 'Voice calls and SMS',
    summary: 'Optional multilingual call or message notifications for selected farm events.',
    stage: 'Proposed', icon: Icons.call_outlined,
    dependencies: 'Farmer consent, language review, notification preferences and a messaging provider.',
    caution: 'Requires opt-in, quiet-hour controls, delivery status and clear recurring-cost disclosure.'),
  FeaturePlan(id: 'pashu-vision', name: 'PashuVision', subtitle: 'Visual animal screening',
    summary: 'A future, optional photo workflow for flagging visible signs for a human to review.',
    stage: 'Research required', icon: Icons.camera_alt_outlined,
    dependencies: 'Farmer-captured images, privacy controls, representative labelled data and validation.',
    caution: 'Image output cannot diagnose disease; seek veterinary review for concerns.'),
  FeaturePlan(id: 'geofence-safety', name: 'GeoFence & Safety', subtitle: 'Optional location alerts',
    summary: 'Show last-known location and, if supported, notify an authorized user about a possible boundary crossing.',
    stage: 'Optional future', icon: Icons.fence_outlined,
    dependencies: 'GPS-capable collar, permission, location freshness, map support and configured boundaries.',
    caution: 'Location is last-known, may be stale or unavailable, and is sensitive farm data.'),
  FeaturePlan(id: 'herd-intelligence', name: 'Herd Intelligence', subtitle: 'Group-level analytics',
    summary: 'Summarize herd trends, data coverage and possible patterns that may need attention.',
    stage: 'Planned', icon: Icons.insights_outlined,
    dependencies: 'Enough comparable records, transparent coverage rules and farm-level reports.',
    caution: 'Do not treat a herd average as an individual animal assessment.'),
  FeaturePlan(id: 'offline-sync', name: 'Offline-First Sync', subtitle: 'Reliable collection and later upload',
    summary: 'Cache gateway readings on the phone, resume interrupted uploads and acknowledge only cloud-decided records.',
    stage: 'Planned · mock only in v0.1', icon: Icons.sync,
    dependencies: 'Gateway API, cloud API, durable local store, idempotency and Android/iOS network testing.',
    caution: 'A downloaded or uploaded reading is not synced until the cloud result is saved and gateway acknowledgement completes.'),
  FeaturePlan(id: 'vet-assistant', name: 'VetGPT Assistant', subtitle: 'Guided livestock information',
    summary: 'A future question-and-answer helper for general livestock information in simple language.',
    stage: 'Research required', icon: Icons.smart_toy_outlined,
    dependencies: 'Reviewed content, language support, privacy controls and escalation guidance.',
    caution: 'Not a veterinarian or diagnostic tool. Direct urgent or uncertain concerns to a qualified professional.'),
  FeaturePlan(id: 'collar-health', name: 'Collar Health Monitor', subtitle: 'Device battery and signal status',
    summary: 'Surface battery, last-heard time, sensor faults and gateway/storage status when devices report them.',
    stage: 'Planned', icon: Icons.battery_charging_full_outlined,
    dependencies: 'Firmware telemetry, gateway status API and plain-language thresholds.',
    caution: 'Show last update time; do not imply a device is working when telemetry is stale.'),
];

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        _tab('/home', const HomeScreen()),
        _tab('/cattle', const CattleScreen()),
        _tab('/collect', const CollectScreen()),
        _tab('/alerts', const AlertsScreen()),
        _tab('/more', const MoreScreen()),
      ],
    ),
    GoRoute(path: '/cow/:id', builder: (context, state) =>
      CowDetailScreen(cowId: state.pathParameters['id']!)),
    GoRoute(path: '/features', builder: (context, state) => const FeatureRoadmapScreen()),
    GoRoute(path: '/features/:featureId', builder: (context, state) =>
      FeatureDetailScreen(featureId: state.pathParameters['featureId']!)),
  ],
);

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

class PashuSaathiApp extends StatelessWidget {
  const PashuSaathiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'PashuSaathi AI',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: leaf, surface: canvas),
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(backgroundColor: canvas, foregroundColor: ink,
        centerTitle: false, elevation: 0),
      cardTheme: CardThemeData(
        color: Colors.white, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE6E8DD))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: lime.withValues(alpha: .75),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 11, fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700 : FontWeight.w500)),
      ),
    ),
    routerConfig: appRouter,
  );
}

class MainShell extends StatelessWidget {
  const MainShell({required this.shell, super.key});
  final StatefulNavigationShell shell;
  static const labels = ['Home', 'Cattle', 'Collect', 'Alerts', 'More'];
  static const icons = [Icons.home_outlined, Icons.pets_outlined, Icons.sync,
    Icons.notifications_none_rounded, Icons.more_horiz];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: shell),
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (index) => shell.goBranch(index,
        initialLocation: index == shell.currentIndex),
      destinations: List.generate(labels.length, (i) => NavigationDestination(
        icon: Icon(icons[i]), label: labels[i])),
    ),
  );
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cows = ref.watch(cowsProvider);
    final open = ref.watch(alertsProvider).where((a) => !a.acknowledged).length;
    return PageFrame(title: 'Farm overview', child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        const DemoBanner(),
        const SizedBox(height: 18),
        Text('Namaste 👋', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800, color: forest)),
        const Text('Here’s your sample herd at a glance.'),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: MetricCard(icon: Icons.pets_outlined,
            value: '${cows.length}', label: 'Cattle')),
          const SizedBox(width: 10),
          Expanded(child: MetricCard(icon: Icons.info_outline,
            value: '$open', label: 'Needs attention')),
        ]),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ready to collect?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
            const SizedBox(height: 5),
            const Text('This demo uses simulated gateway data.'),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => context.go('/collect'),
              icon: const Icon(Icons.sync), label: const Text('Collect sample data')),
          ]))),
        const SizedBox(height: 12),
        Card(child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push('/features'),
          child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFEAF1DE), foregroundColor: forest,
              child: Icon(Icons.auto_awesome_outlined)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Explore the feature roadmap', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 3), Text('10 ideas planned for future versions'),
            ])),
            const Icon(Icons.chevron_right),
          ])),
        )),
        const SizedBox(height: 18),
        const SectionTitle('Your cattle'),
        const SizedBox(height: 9),
        ...cows.map((cow) => Padding(padding: const EdgeInsets.only(bottom: 9),
          child: CowTile(cow: cow, onTap: () => context.push('/cow/${cow.id}')))),
      ],
    ));
  }
}

class CattleScreen extends ConsumerWidget {
  const CattleScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => PageFrame(
    title: 'Cattle', child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [const DemoBanner(), const SizedBox(height: 14),
        Text('${ref.watch(cowsProvider).length} sample profiles'),
        const SizedBox(height: 10),
        ...ref.watch(cowsProvider).map((cow) => Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: CowTile(cow: cow, onTap: () => context.push('/cow/${cow.id}')))),
      ]));
}

class CowDetailScreen extends ConsumerWidget {
  const CowDetailScreen({required this.cowId, super.key});
  final String cowId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final found = ref.watch(cowsProvider).where((cow) => cow.id == cowId);
    if (found.isEmpty) return const Scaffold(body: Center(child: Text('Sample profile not found.')));
    final cow = found.first;
    return Scaffold(appBar: AppBar(title: Text(cow.name)), body: ListView(
      padding: const EdgeInsets.all(18), children: [
        const DemoBanner(), const SizedBox(height: 14),
        InfoTile(icon: Icons.category_outlined, title: 'Breed', value: cow.breed),
        InfoTile(icon: Icons.sensors_outlined, title: 'Collar', value: '${cow.collar} · sample assignment'),
        InfoTile(icon: Icons.timeline, title: 'Activity index', value: '${cow.activity.toStringAsFixed(2)} · illustrative'),
        const SizedBox(height: 10), Text(cow.age),
        const SizedBox(height: 12),
        const Text('These sample readings are not a diagnosis. Contact a veterinarian for animal-health concerns.'),
      ],
    ));
  }
}

class CollectScreen extends ConsumerWidget {
  const CollectScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(collectionProvider);
    return PageFrame(title: 'Collect data', child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        const DemoBanner(), const SizedBox(height: 14),
        const InfoTile(icon: Icons.router_outlined, title: 'Gateway',
          value: 'Mock gateway · no hardware connected'),
        const SizedBox(height: 16),
        if (state.running) ...[
          const LinearProgressIndicator(), const SizedBox(height: 10),
          const Text('Simulating collection…'),
        ] else if (state.complete) ...[
          const Icon(Icons.check_circle_outline, size: 42, color: leaf),
          const SizedBox(height: 8),
          Text('Demo complete', style: Theme.of(context).textTheme.titleLarge),
          const Text('2 sample records reviewed. No hardware was contacted.'),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => ref.read(collectionProvider.notifier).reset(),
            child: const Text('Run again')),
        ] else ...[
          const Text('Try the collection flow with local sample data.'),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: () => ref.read(collectionProvider.notifier).collect(),
            icon: const Icon(Icons.play_arrow), label: const Text('Start simulation')),
        ],
      ],
    ));
  }
}

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsProvider);
    return PageFrame(title: 'Alerts', child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        const DemoBanner(), const SizedBox(height: 12),
        if (alerts.isEmpty) const Text('No sample alerts.')
        else ...alerts.map((alert) => Card(margin: const EdgeInsets.only(bottom: 10),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Icon(Icons.info_outline, color: leaf),
                const SizedBox(width: 8), Expanded(child: Text(alert.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)))]),
              const SizedBox(height: 8),
              Text('Cow: ${cowName(ref, alert.cowId)} · ${alert.window}'),
              const SizedBox(height: 8), Text(alert.detail),
              const SizedBox(height: 10),
              if (alert.acknowledged)
                const Chip(avatar: Icon(Icons.check, size: 16), label: Text('Acknowledged in demo'))
              else OutlinedButton(onPressed: () {
                ref.read(alertsProvider.notifier).state = alerts.map((item) =>
                  item.id == alert.id ? item.copyWith(acknowledged: true) : item).toList();
              }, child: const Text('Acknowledge sample alert')),
            ],
          )))),
      ],
    ));
  }
}

String cowName(WidgetRef ref, String id) {
  for (final cow in ref.watch(cowsProvider)) { if (cow.id == id) return cow.name; }
  return 'Unknown sample cow';
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'More', child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const DemoBanner(), const SizedBox(height: 12),
      const InfoTile(icon: Icons.router_outlined, title: 'Gateway', value: 'Mock only · not paired'),
      const InfoTile(icon: Icons.settings_outlined, title: 'Settings', value: 'Prototype settings'),
      const InfoTile(icon: Icons.info_outline, title: 'About', value: 'PashuSaathi AI · v0.1.0'),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.auto_awesome_outlined, color: forest), SizedBox(width: 8),
            Expanded(child: Text('More ways to support your herd',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))]),
          const SizedBox(height: 6),
          const Text('Ten product ideas are mapped here for future development. They are not active features yet.'),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(onPressed: () => context.push('/features'),
            icon: const Icon(Icons.grid_view_rounded), label: const Text('Explore feature roadmap')),
        ],
      ))),
    ],
  ));
}

class FeatureRoadmapScreen extends StatelessWidget {
  const FeatureRoadmapScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Feature roadmap')),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFEAF0DF), borderRadius: BorderRadius.circular(16)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, color: forest), SizedBox(width: 10),
          Expanded(child: Text('Roadmap only · These ideas are not implemented in v0.1. Each card shows what may be added and what it depends on.')),
        ])),
      const SizedBox(height: 12),
      ...featurePlans.map((feature) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: FeatureCard(feature: feature, onTap: () => context.push('/features/${feature.id}')),
      )),
    ]),
  );
}

class FeatureDetailScreen extends StatelessWidget {
  const FeatureDetailScreen({required this.featureId, super.key});
  final String featureId;
  @override
  Widget build(BuildContext context) {
    final matches = featurePlans.where((item) => item.id == featureId);
    if (matches.isEmpty) return const Scaffold(body: Center(child: Text('Feature not found.')));
    final feature = matches.first;
    return Scaffold(appBar: AppBar(title: Text(feature.name)),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const DemoBanner(), const SizedBox(height: 14),
        Icon(feature.icon, size: 42, color: leaf), const SizedBox(height: 8),
        Text(feature.subtitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8), Text(feature.summary),
        const SizedBox(height: 14), FeatureStageBadge(stage: feature.stage),
        const SizedBox(height: 18),
        InfoTile(icon: Icons.extension_outlined, title: 'What this needs', value: feature.dependencies),
        InfoTile(icon: Icons.health_and_safety_outlined, title: 'Safety and limits', value: feature.caution),
        const SizedBox(height: 8),
        const Text('This is a planning placeholder. No live service, sensor, AI model, notification provider or location tracking is connected.'),
      ]));
  }
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({required this.feature, required this.onTap, super.key});
  final FeaturePlan feature;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(child: InkWell(
    borderRadius: BorderRadius.circular(20), onTap: onTap,
    child: Padding(padding: const EdgeInsets.all(15), child: Row(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(backgroundColor: const Color(0xFFEAF1DE), foregroundColor: forest,
          child: Icon(feature.icon)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(feature.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(feature.subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8), FeatureStageBadge(stage: feature.stage),
        ])),
        const Icon(Icons.chevron_right),
      ],
    )),
  ));
}

class FeatureStageBadge extends StatelessWidget {
  const FeatureStageBadge({required this.stage, super.key});
  final String stage;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xFFF0F0E8), borderRadius: BorderRadius.circular(20)),
    child: Text(stage, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: forest)),
  );
}

class PageFrame extends StatelessWidget {
  const PageFrame({required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [child]),
  );
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(color: lime.withValues(alpha: .48),
      borderRadius: BorderRadius.circular(14)),
    child: const Row(children: [Icon(Icons.science_outlined, size: 19, color: forest),
      SizedBox(width: 8), Expanded(child: Text('SIMULATED DATA · No live animal or hardware data',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: forest)))]),
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard({required this.icon, required this.value, required this.label, super.key});
  final IconData icon;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [Icon(icon, color: leaf), const SizedBox(height: 9),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800, color: forest)), Text(label)],
    )));
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700));
}

class CowTile extends StatelessWidget {
  const CowTile({required this.cow, required this.onTap, super.key});
  final Cow cow;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    minVerticalPadding: 10, onTap: onTap,
    leading: const CircleAvatar(backgroundColor: Color(0xFFEAF1DE),
      foregroundColor: forest, child: Icon(Icons.pets_outlined)),
    title: Text(cow.name, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text('${cow.breed} · ${cow.collar} · sample'),
    trailing: const Icon(Icons.chevron_right),
  ));
}

class InfoTile extends StatelessWidget {
  const InfoTile({required this.icon, required this.title, required this.value, super.key});
  final IconData icon;
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(leading: Icon(icon, color: leaf), title: Text(title), subtitle: Text(value)));
}
