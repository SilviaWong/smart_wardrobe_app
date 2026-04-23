import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/screens/main_screen.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WardrobeProvider()..fetchItems()),
      ],
      child: const SmartWardrobeApp(),
    ),
  );
}

class SmartWardrobeApp extends StatelessWidget {
  const SmartWardrobeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Wardrobe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}
