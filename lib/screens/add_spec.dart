import 'package:flutter/material.dart';

class AddSpec extends StatefulWidget {
  final String partName;

  const AddSpec({super.key, required this.partName});

  @override
  _AddSpecState createState() => _AddSpecState();
}

class _AddSpecState extends State<AddSpec> {
  // Create controllers for each input field.
  final TextEditingController _specController1 = TextEditingController();
  final TextEditingController _specController2 = TextEditingController();
  final TextEditingController _specController3 = TextEditingController();
  final TextEditingController _specController4 = TextEditingController();
  final TextEditingController _specController5 = TextEditingController();

  // This function builds each input field.
  Widget _buildInputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              "$label:",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // This function collects the entered specifications and returns them via Navigator.pop.
  void _saveSpecs() {
    // Build a map for specifications with initial quantity 0.
    final Map<String, int> specsMap = {};
    if (_specController1.text.trim().isNotEmpty) {
      specsMap[_specController1.text.trim()] = 0;
    }
    if (_specController2.text.trim().isNotEmpty) {
      specsMap[_specController2.text.trim()] = 0;
    }
    if (_specController3.text.trim().isNotEmpty) {
      specsMap[_specController3.text.trim()] = 0;
    }
    if (_specController4.text.trim().isNotEmpty) {
      specsMap[_specController4.text.trim()] = 0;
    }
    if (_specController5.text.trim().isNotEmpty) {
      specsMap[_specController5.text.trim()] = 0;
    }

    // If no specs are entered, show an alert.
    if (specsMap.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("No Specifications"),
            content: const Text("Please enter at least one specification."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("OK"),
              )
            ],
          );
        },
      );
      return;
    }

    // Show a confirmation dialog before returning the specs.
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Changes"),
          content: const Text("Are you sure about your specifications?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss dialog.
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss confirmation dialog.
                // Return the new specs map to the caller.
                Navigator.of(context).pop(specsMap);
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
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(106, 79, 240, 1.2),
        title: Text("Add Specifications - ${widget.partName}"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputField("Specification 1", _specController1),
            _buildInputField("Specification 2", _specController2),
            _buildInputField("Specification 3", _specController3),
            _buildInputField("Specification 4", _specController4),
            _buildInputField("Specification 5", _specController5),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _saveSpecs,
                child: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
