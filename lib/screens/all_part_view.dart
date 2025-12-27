import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import '../models/part.dart'; // Ensure correct import path
import 'part_view.dart';
import 'package:kiu_final/screens/edit_part.dart';

class AllPartView extends StatefulWidget {
  const AllPartView({super.key});

  @override
  _AllPartViewState createState() => _AllPartViewState();
}

class _AllPartViewState extends State<AllPartView> {
  late Box<Part> partsBox;

  @override
  void initState() {
    super.initState();
    // Ensure the Hive box is open before accessing it
    partsBox = Hive.box<Part>('partsBox');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Parts"),
        backgroundColor: Color.fromRGBO(106, 79, 240, 1.2),
      ),
      body: ValueListenableBuilder(
        valueListenable: partsBox.listenable(), // Auto-refresh when Hive data changes
        builder: (context, Box<Part> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text("No parts available."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final part = box.getAt(index);
              return part != null ? _buildPartCard(context, part, index) : const SizedBox();
            },
          );
        },
      ),
    );
  }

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
        margin: const EdgeInsets.symmetric(vertical: 8),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${part.name} (Qty: ${part.quantity})",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (part.specs.isNotEmpty)
                Column(
                  children: part.specs.entries
                      .map((entry) => _buildSpecRow(entry.key, entry.value))
                      .toList(),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showOptionsMenu(context, part, index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, int quantity) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
          Text("Qty: $quantity"),
        ],
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, Part part, int index) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Part"),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditPart(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text("Delete Part"),
              onTap: () async {
                Navigator.of(context).pop(); // Close the bottom sheet
                _showDeleteConfirmationDialog(context, index); // Show confirmation dialog
              },
            ),
          ],
        );
      },
    );
  }

  // Confirmation dialog for deleting a part
  void _showDeleteConfirmationDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Part"),
          content: const Text("Are you sure you want to delete this part? The all Specifications With this part also be Deleted can't be able to retrive.."),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Close the dialog
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context); // Close the dialog
                await partsBox.deleteAt(index); // Delete the part
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }
}