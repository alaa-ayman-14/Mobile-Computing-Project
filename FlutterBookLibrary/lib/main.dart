import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/book_provider.dart';
import 'providers/note_provider.dart';
import 'screens/home/home_screen.dart';
import 'package:flutter/services.dart';


void main() {
  //SystemChrome.setSystemUIOverlayStyle(
  //const SystemUiOverlayStyle(
 //   systemNavigationBarColor: Color(0xFF795548),
 //   systemNavigationBarIconBrightness: Brightness.light,
  //),
//);
 WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0xFF795548),
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Color(0xFF795548),
      systemNavigationBarContrastEnforced: false,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BookProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NoteProvider(),
        ),
      ],
      child: const BookLibraryApp(),
    ),
  );
}


class BookLibraryApp extends StatelessWidget {
  const BookLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Library',
      theme: AppTheme.lightTheme,

     home: const HomeScreen(),
    );
  }
}
