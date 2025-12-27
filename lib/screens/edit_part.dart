import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'add_spec.dart';
import '../models/part.dart';

class EditPart extends StatefulWidget {
  const EditPart({super.key});

  @override
  _EditPartState createState() => _EditPartState();
}

class _EditPartState extends State<EditPart> {
  final TextEditingController _searchController = TextEditingController();
  late Box<Part> partsBox;

  @override
  void initState() {
    super.initState();
    partsBox = Hive.box<Part>('partsBox');
    _searchController.addListener(() => setState(() {})); // Listen for search input changes
  }

  // Renames the part's name. [KEPT FROM ORIGINAL]
  void _renamePart(Part part) {
    TextEditingController renameController = TextEditingController(text: part.name);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Part"),
          content: TextField(
            controller: renameController,
            decoration: const InputDecoration(hintText: "Enter new part name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                final newName = renameController.text.trim();
                if (newName.isNotEmpty) {
                  setState(() {
                    part.name = newName;
                  });
                  part.save();
                  Navigator.pop(context);
                  _showConfirmation("Part renamed successfully");
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  // Renames a specification. [KEPT FROM ORIGINAL]
  void _renameSpec(Part part, int specIndex) {
    TextEditingController renameController = TextEditingController();
    final specEntries = part.specs.entries.toList();
    final oldKey = specEntries[specIndex].key;
    final oldQuantity = specEntries[specIndex].value;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Specification"),
          content: TextField(
            controller: renameController,
            decoration: const InputDecoration(hintText: "Enter new name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                final newKey = renameController.text.trim();
                if (newKey.isNotEmpty) {
                  setState(() {
                    part.specs.remove(oldKey);
                    part.specs[newKey] = oldQuantity;
                  });
                  part.save();
                  Navigator.pop(context);
                  _showConfirmation("Specification renamed successfully");
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  // Deletes a specification with a confirmation dialog. [KEPT FROM ORIGINAL]
  void _deleteSpec(Part part, int specIndex) {
    final specEntries = part.specs.entries.toList();
    final keyToRemove = specEntries[specIndex].key;
    final quantity = specEntries[specIndex].value;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: Text("Are you sure you want to delete the Specification \"$keyToRemove\" - Qty: $quantity?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  part.specs.remove(keyToRemove);
                });
                part.save();
                Navigator.pop(context);
                _showConfirmation("Specification deleted successfully");
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // Opens the AddSpec page and updates specs. [KEPT FROM ORIGINAL]
  void _addSpec(int partIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddSpec(partName: partsBox.getAt(partIndex)!.name),
      ),
    ).then((result) {
      if (result != null && result is Map<String, int>) {
        setState(() {
          partsBox.getAt(partIndex)!.specs.addAll(result);
          partsBox.getAt(partIndex)!.save();
        });
        _showConfirmation("Specification added successfully");
      }
    });
  }

  // Confirmation message helper [KEPT FROM ORIGINAL]
  void _showConfirmation(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Part"),
        backgroundColor: Color.fromRGBO(106, 79, 240, 1.2),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search Part...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: partsBox.listenable(),
                builder: (context, Box<Part> box, _) {
                  final searchQuery = _searchController.text.toLowerCase();

                  // Filter parts based on search query
                  final List<int> matchingIndices = [];
                  for (int i = 0; i < box.length; i++) {
                    final part = box.getAt(i);
                    if (part != null &&
                        part.name.toLowerCase().contains(searchQuery)) {
                      matchingIndices.add(i);
                    }
                  }

                  if (box.isEmpty) {
                    return const Center(child: Text("No parts available."));
                  }

                  if (matchingIndices.isEmpty) {
                    return const Center(child: Text("No parts found."));
                  }

                  return ListView.builder(
                    itemCount: matchingIndices.length,
                    itemBuilder: (context, listIndex) {
                      final partIndex = matchingIndices[listIndex];
                      final part = box.getAt(partIndex);
                      if (part == null) return const SizedBox();

                      return Card(
                        child: ExpansionTile(
                          title: Row(
                            children: [
                              Expanded(
                                child: Text("${part.name} (Qty: ${part.quantity})"),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _renamePart(part),
                              ),
                            ],
                          ),
                          children: [
                            ...part.specs.entries.toList().asMap().entries.map((entry) {
                              int specIndex = entry.key;
                              var spec = entry.value;
                              return ListTile(
                                title: Text(spec.key),
                                trailing: PopupMenuButton(
                                  onSelected: (value) {
                                    if (value == "rename") {
                                      _renameSpec(part, specIndex);
                                    } else if (value == "delete") {
                                      _deleteSpec(part, specIndex);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: "rename",
                                      child: Text("Rename"),
                                    ),
                                    const PopupMenuItem(
                                      value: "delete",
                                      child: Text("Delete"),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            TextButton(
                              onPressed: () => _addSpec(partIndex),
                              child: const Text("Add Spec"),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}