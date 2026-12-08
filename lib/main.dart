import 'package:app_ifacil/login_screen.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_ifacil/Professor/home.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //inicialização do firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //configuração da interface
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IFácil',
      debugShowCheckedModeBanner: false,
      // Tema central: toda AppBar, spinner etc. já sai com a cor do app.
      theme: ThemeData(
        fontFamily: 'Google',
        scaffoldBackgroundColor: Pallete.backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Pallete.greenColor,
          primary: Pallete.greenColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Pallete.greenColor,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'Google',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        // Campos de texto e dropdowns no estilo do app de ticket.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Pallete.backgroundColor,
          hintStyle: const TextStyle(color: Pallete.textSecondary),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: _borda(Pallete.borderColor),
          enabledBorder: _borda(Pallete.borderColor),
          focusedBorder: _borda(Pallete.greenColor, largura: 2),
          errorBorder: _borda(Pallete.dangerColor),
          focusedErrorBorder: _borda(Pallete.dangerColor, largura: 2),
        ),
        chipTheme: const ChipThemeData(
          backgroundColor: Pallete.backgroundColor,
          selectedColor: Pallete.greenLight,
          side: BorderSide(color: Pallete.borderColor),
          shape: StadiumBorder(),
          showCheckmark: false,
        ),
      ),
      home: FirebaseAuth.instance.currentUser == null
          ? const LoginScreen()
          : const ProfessorHome(),
    );
  }

  static OutlineInputBorder _borda(Color cor, {double largura = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: cor, width: largura),
      );
}
