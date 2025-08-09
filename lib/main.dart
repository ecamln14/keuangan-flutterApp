import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'Routes/routes.dart';

Future<void> main() async {
  // Tambahkan ini untuk memastikan binding diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // Request permission jika diperlukan (sesuaikan dengan kebutuhan)
  await Permission.notification.isDenied.then((value) {
    if (value) {
      Permission.notification.request();
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: AppRoutes.start1,
      routes: AppRoutes.routes,
      title: 'DompetQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      // Tambahkan navigator observer untuk debugging
      navigatorObservers: [MyNavigatorObserver()],
    );
  }
}

// Helper untuk debugging navigasi
class MyNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('Pushed route: ${route.settings.name}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('Popped route: ${route.settings.name}');
  }
}