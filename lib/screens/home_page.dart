import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import '../models/part.dart';
import 'package:kiu_final/screens/part_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _sidebarAnimation;
  bool _isSidebarVisible = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _sidebarAnimation = Tween<double>(begin: -300, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
      if (_isSidebarVisible) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _exitApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Exit App"),
        content: const Text("Are you sure you want to exit the app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              SystemNavigator.pop(); // Exit the app
            },
            child: const Text("Exit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("KIU - Keep It Updated"),
        backgroundColor: Color.fromRGBO(106, 79, 240, 1.2),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: User Image & Menu Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage('assets/person.png'), // Add your image path here
                      ),
                      IconButton(
                        icon: const Icon(Icons.menu, size: 30),
                        onPressed: _toggleSidebar,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Search Bar with Search Icon
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search parts...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value.toLowerCase();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.search, size: 30),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Last Edited Parts List
                  Container(
                    width: double.infinity,
                    height: 390,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FutureBuilder(
                      future: Hive.openBox<Part>('partsBox'),
                      builder: (context, AsyncSnapshot<Box<Part>> snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        var partsBox = snapshot.data!;
                        return ValueListenableBuilder(
                          valueListenable: partsBox.listenable(),
                          builder: (context, Box<Part> box, _) {
                            var parts = box.values.toList();
                            parts.sort((a, b) => b.lastEdited!.compareTo(a.lastEdited!));

                            // Filter parts based on search query
                            if (_searchQuery.isNotEmpty) {
                              parts = parts.where((part) =>
                                  part.name.toLowerCase().contains(_searchQuery)).toList();
                            }

                            return ListView.builder(
                              itemCount: parts.length,
                              itemBuilder: (context, index) {
                                final part = parts[index];
                                return _buildPartCard(context, part, index);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bottom Buttons: Add Part & See All Parts
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/addPart');
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                        ),
                        child: const Text("Add Part"),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/allParts');
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                        ),
                        child: const Text("See All Parts"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Sidebar with Animation
          if (_isSidebarVisible)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _sidebarAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_sidebarAnimation.value, 0),
                    child: Container(
                      width: 250,
                      color: Color.fromRGBO(106, 79, 240, 1.2),
                      child: Column(
                        children: [
                          const SizedBox(height: 100),
                          ListTile(
                            leading: const Icon(Icons.settings, color: Colors.white),
                            title: const Text("Database Settings", style: TextStyle(color: Colors.white)),
                            onTap: () {
                              // Navigate to database settings
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.exit_to_app, color: Colors.white),
                            title: const Text("Exit", style: TextStyle(color: Colors.white)),
                            onTap: _exitApp,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // Method to build a part card
  Widget _buildPartCard(BuildContext context, Part part, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PartView(
              partKey: index,
              partName: part.name,
              initialQuantity: part.quantity,
              partDescription: part.description ?? '',
              initialSpecs: part.specs,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                part.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text("Quantity: ${part.quantity}"),
              const SizedBox(height: 8),
              Text("Last Edited: ${part.lastEdited.toString()}"),
            ],
          ),
        ),
      ),
    );
  }
}