import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/explorer/presentation/variant_explorer_screen.dart';

class AtyafApp extends StatelessWidget {
  const AtyafApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'أطياف القراءات',
        debugShowCheckedModeBanner: false,
        theme: AtyafTheme.light(),
        home: const HomeScreen(),
        routes: {
          '/variants': (_) => const VariantExplorerScreen(),
          '/search': (_) => const VariantExplorerScreen(searchMode: true),
        },
      );
}
