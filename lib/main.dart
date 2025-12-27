import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_page.dart';
import 'screens/add_part.dart';
import 'screens/edit_part.dart';
import 'screens/all_part_view.dart';
import 'models/part.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapter for Part model
  Hive.registerAdapter(PartAdapter());

  // Open partsBox with compaction strategy
  final partsBox = await Hive.openBox<Part>('partsBox',
    compactionStrategy: (entries, deletedEntries) => deletedEntries > 1,
  );

  // Migrate existing parts
  for (final key in partsBox.keys) {
    final part = partsBox.get(key);
    if (part != null && part.lastEdited == null) {
      part.lastEdited = DateTime.now();
      await partsBox.put(key, part); // Properly update the box
    }
  }

  // Open additional Hive boxes
  await Hive.openBox<List<String>>('partSpecs');
  await Hive.openBox<Map<String, int>>('specQuantities');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KIU - Keep It Updated',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      routes: {
        '/': (context) => const HomePage(),
        '/addPart': (context) => const AddPart(),
        '/editPart': (context) => const EditPart(),
        '/allParts': (context) => const AllPartView(),
      },
    );
  }
}
