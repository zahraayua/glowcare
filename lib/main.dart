import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/login_page.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      // Konfigurasi ini hanya dipakai saat berjalan di web (Chrome).
      // Di Android, Firebase membaca dari google-services.json.
      options: kIsWeb
          ? const FirebaseOptions(
              apiKey: 'AIzaSyAhjTruMy4ntei0EYooRgD39ch3qQmWVRQ',
              authDomain: 'glow-care-925c2.firebaseapp.com',
              projectId: 'glow-care-925c2',
              storageBucket: 'glow-care-925c2.firebasestorage.app',
              messagingSenderId: '342346865954',
              appId: '1:342346865954:web:f21f61c979d69a34df197b',
            )
          : null,
    );
  } catch (e) {
    debugPrint('Firebase gagal diinisialisasi: $e');
  }

  runApp(const MyFlutter());
}

class MyFlutter extends StatelessWidget {
  const MyFlutter({super.key});

  @override
  Widget build(BuildContext context) {
    const yellow = Color(0xFFFFE9A8);
    const background = Color(0xFFFFFBF0);
    const rose = Color(0xFFF7B6CB);
    const roseDeep = Color(0xFFE98BAB);
    const plum = Color(0xFF5E3B4D);
    const plumLight = Color(0xFF9A7486);

    return MaterialApp(
      title: 'GlowCare',
      debugShowCheckedModeBanner: false,

      // Di layar lebar (web/desktop) aplikasi ditampilkan dalam bingkai
      // seukuran HP supaya tampilan tidak melebar dan renggang.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final content = child ?? const SizedBox.shrink();
        if (media.size.width <= 600) return content;

        const frameWidth = 430.0;
        final frameHeight = media.size.height > 120 ? media.size.height - 48 : media.size.height;
        return Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [yellow, rose],
            ),
          ),
          child: Container(
            width: frameWidth,
            height: frameHeight,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x335E3B4D),
                  blurRadius: 30,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: MediaQuery(
              data: media.copyWith(
                size: Size(frameWidth, frameHeight),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: content,
            ),
          ),
        );
      },

      theme: ThemeData(
        useMaterial3: true,

        fontFamily: GoogleFonts.poppins().fontFamily,

        colorScheme: ColorScheme.fromSeed(
          seedColor: rose,
        ).copyWith(
          primary: roseDeep,
          onPrimary: Colors.white,
          surface: background,
          onSurface: plum,
        ),

        scaffoldBackgroundColor: background,

        // Tema AppBar
        appBarTheme: AppBarTheme(
          backgroundColor: yellow,
          foregroundColor: plum,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            color: plum,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Tema tombol
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: roseDeep,
            foregroundColor: Colors.white,
            elevation: 0,
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: roseDeep,
            textStyle: GoogleFonts.poppins(),
          ),
        ),

        // Tema input
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: background,
          labelStyle: GoogleFonts.poppins(
            color: plumLight,
          ),
          hintStyle: GoogleFonts.poppins(
            color: plumLight,
          ),
          prefixIconColor: roseDeep,
          suffixIconColor: plumLight,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: yellow,
              width: 1.5,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: roseDeep,
              width: 2,
            ),
          ),
        ),

        // Tema SnackBar
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      home: const LoginPage(),
    );
  }
}