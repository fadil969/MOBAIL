import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

// Routes
import 'app/routes/app_pages.dart';

// Services
import 'app/services/auth_service.dart';
import 'app/services/border_shop_service.dart';
import 'app/services/firestore_service.dart';
import 'app/services/supabase_storage_service.dart';
import 'firebase_options.dart';

void main() async {
  // Wajib dipanggil sebelum Firebase.initializeApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Daftarkan services global agar bisa diakses di seluruh app
  Get.put<AuthService>(AuthService(), permanent: true);
  Get.put<FirestoreService>(FirestoreService(), permanent: true);
  Get.put<BorderShopService>(BorderShopService(), permanent: true);
  await Get.putAsync<SupabaseStorageService>(
    () => SupabaseStorageService().init(),
    permanent: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Nusava',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Poppins'),

      // Halaman pertama yang muncul saat app dibuka
      initialRoute: Routes.SPLASHSCREEN,

      // Semua route didefinisikan di AppPages
      getPages: AppPages.routes,
    );
  }
}
