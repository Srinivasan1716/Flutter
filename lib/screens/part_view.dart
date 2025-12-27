import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/part.dart';

class PartView extends StatefulWidget {
  final int partKey;
  final String partName;
  final int initialQuantity;
  final String partDescription;
  final Map<String, int> initialSpecs;

  const PartView({
    super.key,
    required this.partKey,
    required this.partName,
    required this.initialQuantity,
    required this.partDescription,
    required this.initialSpecs,
  });

  @override
  _PartViewState createState() => _PartViewState();
}

class _PartViewState extends State<PartView> {
  late int partQuantity;
  late Map<String, int> specifications;
  late TextEditingController _descriptionController;
  bool isEditingDescription = false;

  @override
  void initState() {
    super.initState();
    partQuantity = widget.initialQuantity;
    specifications = Map<String, int>.from(widget.initialSpecs);
    _descriptionController = TextEditingController(text: widget.partDescription);
  }

  void _incrementPart() {
    setState(() => partQuantity++);
  }

  void _decrementPart() {
    if (partQuantity > 0) {
      setState(() => partQuantity--);
    }
  }

  void _incrementSpec(String key) {
    setState(() => specifications[key] = (specifications[key] ?? 0) + 1);
  }

  void _decrementSpec(String key) {
    if ((specifications[key] ?? 0) > 0) {
      setState(() => specifications[key] = (specifications[key] ?? 0) - 1);
    }
  }

  Future<void> _saveQuantity(int newQuantity) async {
    setState(() => partQuantity = newQuantity);
  }

  Future<void> _saveSpecQuantity(String key, int newQuantity) async {
    setState(() => specifications[key] = newQuantity);
  }

  void _showQuantityInputDialog(bool isSpec, {String? specKey}) {
    int currentValue = isSpec ? (specifications[specKey] ?? 0) : partQuantity;
    TextEditingController controller = TextEditingController(text: currentValue.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isSpec ? "Enter Specification Quantity" : "Enter Part Quantity"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter quantity"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              int newValue = int.tryParse(controller.text) ?? currentValue;
              if (isSpec && specKey != null) {
                _saveSpecQuantity(specKey, newValue);
              } else {
                _saveQuantity(newValue);
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showSaveConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Save"),
        content: const Text("Are you sure you want to save the changes?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              var box = Hive.box<Part>('partsBox');
              Part? part = box.getAt(widget.partKey);
              if (part != null) {
                part.quantity = partQuantity;
                part.specs = specifications;
                part.description = _descriptionController.text;
                part.lastEdited = DateTime.now(); // Update last edited time
                await part.save();
              }
              Navigator.pop(context); // Close confirmation dialog
              Navigator.pop(context); // Close PartView screen and return to previous screen
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.partName)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.partName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(thickness: 1, color: Colors.black),
            const SizedBox(height: 10),
            const Text("Part Quantity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(icon: const Icon(Icons.remove), onPressed: _decrementPart),
                GestureDetector(
                  onTap: () => _showQuantityInputDialog(false),
                  child: Text("$partQuantity", style: const TextStyle(fontSize: 18)),
                ),
                IconButton(icon: const Icon(Icons.add), onPressed: _incrementPart),
              ],
            ),
            const SizedBox(height: 21),
            const Text("Specifications", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            specifications.isNotEmpty
                ? Column(
              children: specifications.keys.map((key) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(key, style: const TextStyle(fontSize: 16)),
                        Row(
                          children: [
                            IconButton(icon: const Icon(Icons.remove), onPressed: () => _decrementSpec(key)),
                            GestureDetector(
                              onTap: () => _showQuantityInputDialog(true, specKey: key),
                              child: Text("${specifications[key]}", style: const TextStyle(fontSize: 16)),
                            ),
                            IconButton(icon: const Icon(Icons.add), onPressed: () => _incrementSpec(key)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                );
              }).toList(),
            )
                : const Text("No specifications available."),
            const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              height: 200,
              child: TextField(
                controller: _descriptionController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Enter part description...",
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _showSaveConfirmationDialog,
                child: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
