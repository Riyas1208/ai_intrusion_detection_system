import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/dashboard_controller.dart';
import 'routes/app_router.dart';
import 'utils/constants.dart';

void main() {
  runApp(const IDSApp());
}

class IDSApp extends StatelessWidget {
  const IDSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardController()),
      ],
      child: MaterialApp(
        title: 'AI-Based IDS Dashboard (MVC)',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primarySeed,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: Colors.black,
          fontFamily: 'Roboto',
        ),
        initialRoute: AppRouter.home,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
