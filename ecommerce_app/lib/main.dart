// This imports all the standard Material Design widgets
import 'package:flutter/material.dart';

// 1. Import the Firebase core package
import 'package:firebase_core/firebase_core.dart'; 
// 2. Import the auto-generated Firebase options file
import 'firebase_options.dart'; 

// 1. Import the native splash package
import 'package:flutter_native_splash/flutter_native_splash.dart'; 
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; // 1. ADD THIS IMPORT
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

// 2. --- ADD OUR NEW APP COLOR PALETTE ---
const Color kBlack = Color(0xFF000000); // Pure black
const Color kMediumGray = Color(0xFF666666);      // Medium gray (primary)
const Color kLightGray = Color(0xFFB3B3B3);  // Light gray (secondary)
const Color kVeryLightGray = Color(0xFFF5F5F5);    // Very light gray background
// --- END OF COLOR PALETTE ---

void main() async { // 1. Make the 'main' function asynchronous
  
  // 2. Ensure Flutter is ready before calling native code
  // 1. Preserve the splash screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // 3. Initialize Firebase
  // 2. Initialize Firebase (from Module 1)
  await Firebase.initializeApp(
    // 4. Use the options from our generated file
    options: DefaultFirebaseOptions.currentPlatform, 
  );

  // 3. Set web persistence (Unchanged)
  if (kIsWeb) {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  }

  // Ensure currency/locale formatting defaults to Philippines
  Intl.defaultLocale = 'en_PH';
  await initializeDateFormatting('en_PH', null);

  // 4. --- THIS IS THE FIX ---
  // We manually create the CartProvider instance *before* runApp
  final cartProvider = CartProvider();
  
  // 5. We call our new initialize method *before* runApp
  cartProvider.initializeAuthListener();

  // 5. Run the app (this line is already here)
  // 7. This is the NEW code for runApp
  runApp(
    // 8. We use ChangeNotifierProvider.value
    ChangeNotifierProvider.value(
      value: cartProvider, // 9. We provide the instance we already created
      child: const MyApp(),
    ),
  );

  // 4. Remove the splash screen after app is ready
  FlutterNativeSplash.remove(); 
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. MaterialApp is the root of your app
    return MaterialApp(
      // 2. This removes the "Debug" banner
      debugShowCheckedModeBanner: false, 
      title: 'eCommerce App',
      locale: const Locale('en', 'PH'),
      supportedLocales: const [
        Locale('en', 'PH'),
        Locale('en', ''),
      ],
      
      // 1. --- THIS IS THE NEW, COMPLETE THEME (DARK MODE) ---
      theme: ThemeData(
        // Use Noto Sans globally to ensure the Peso sign (₱) renders
        fontFamily: GoogleFonts.notoSans().fontFamily,
        // 2. Set the main color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: kLightGray, // Light gray primary color for dark mode
          brightness: Brightness.dark, // Dark mode
          primary: kLightGray,
          onPrimary: kBlack, // Black text on light gray buttons
          secondary: kMediumGray,
          background: kBlack, // Black background
          surface: const Color(0xFF1A1A1A), // Dark gray for cards
          onBackground: Colors.white, // White text on black background
          onSurface: Colors.white, // White text on dark surfaces
        ),
        useMaterial3: true,
        
        // 3. Set the background color for all screens
        scaffoldBackgroundColor: kBlack,

        // 4. --- (FIX) APPLY THE GOOGLE FONT ---
        // Apply Noto Sans to all text and keep our color overrides
        textTheme: GoogleFonts.notoSansTextTheme(
          Theme.of(context).textTheme,
        ).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),

        // 5. --- (FIX) GLOBAL BUTTON STYLE ---
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kLightGray, // Light gray buttons
            foregroundColor: kBlack, // Black text on buttons
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Rounded corners
            ),
          ),
        ),

        // 6. --- (FIX) GLOBAL TEXT FIELD STYLE ---
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A1A1A), // Dark gray fill
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[700]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[700]!),
          ),
          labelStyle: TextStyle(color: Colors.grey[300]!),
          hintStyle: TextStyle(color: Colors.grey[500]!),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kLightGray, width: 2.0),
          ),
        ),

        // 7. --- (FIX) GLOBAL CARD STYLE ---
        cardTheme: CardThemeData(
          elevation: 2, // Slightly more elevation for dark mode
          color: const Color(0xFF1A1A1A), // Dark gray cards on black bg
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          // 8. This ensures the images inside the card are rounded
          clipBehavior: Clip.antiAlias, 
        ),
        
        // 9. --- (NEW) GLOBAL APPBAR STYLE ---
        appBarTheme: const AppBarTheme(
          backgroundColor: kBlack, // Black AppBar
          foregroundColor: Colors.white, // White icons and text
          elevation: 0, // No shadow, modern look
          centerTitle: true,
        ),
      ),
      // --- END OF NEW THEME ---

      home: const AuthWrapper(),
    );
  }
}
