import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/vault_item.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'services/notification_service.dart';

void main() async {
  // wajib dipanggil sebelum init plugin async (hive & notifikasi)
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(VaultItemAdapter());
  await Hive.openBox<VaultItem>('vault_items');
  await NotificationService().init();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // pakai getmaterialapp biar fitur getx (routing & controller) jalan
    return GetMaterialApp(
      title: 'VAULTED',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Color(0xFFFAF9F6),
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFFC0A85C)),
      ),
      initialRoute: AppRoutes.login,
      getPages: AppPages.routes,
    );
  }
}
