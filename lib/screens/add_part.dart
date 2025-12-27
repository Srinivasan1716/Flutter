import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/part.dart';

class AddPart extends StatefulWidget {
  const AddPart({super.key});

  @override
  _AddPartState createState() => _AddPartState();
}

class _AddPartState extends State<AddPart> {
  final TextEditingController partNameController = TextEditingController();
  final TextEditingController partQuantityController = TextEditingController();
  final TextEditingController partSizeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  void _savePart() async {
    if (partNameController.text.isEmpty ||
        partQuantityController.text.isEmpty ||
        partSizeController.text.isEmpty ||
        descriptionController.text.isEmpty) {
      _showWarningDialog();
      return;
    }

    final box = Hive.box<Part>('partsBox');

    final newPart = Part(
      name: partNameController.text,
      quantity: int.tryParse(partQuantityController.text) ?? 0,
      size: int.tryParse(partSizeController.text) ?? 0,
      description: descriptionController.text,
    );

    await box.add(newPart);
    Navigator.pop(context);
  }

  void _showWarningDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Warning"),
          content: const Text("Part details are missing. Please fill in all fields."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Part"), backgroundColor: Color.fromRGBO(106, 79, 240, 1.2)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputRow("Part Name", partNameController),
            _buildInputRow("Quantity", partQuantityController),
            _buildInputRow("Part Size", partSizeController),
            _buildInputRow("Description", descriptionController, maxLines: 3),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: _savePart,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              "$label :",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: label == "Quantity" || label == "Part Size"
                  ? TextInputType.number
                  : TextInputType.text,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
