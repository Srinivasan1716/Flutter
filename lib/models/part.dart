import 'package:hive/hive.dart';

part 'part.g.dart';

@HiveType(typeId: 0)
class Part extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int quantity;

  @HiveField(2)
  int size;

  @HiveField(3)
  String? description; // Optional field

  @HiveField(4)
  Map<String, int> specs;

  @HiveField(5) // Changed to unique index
  DateTime lastEdited;


  Part({
    required this.name,
    required this.quantity,
    required this.size,
    this.description,
    Map<String, int>? specs,
    DateTime? lastEdited,
  }) : specs = specs ?? {},
        lastEdited = lastEdited ?? DateTime.now();

  // Operators for size manipulation
  void increaseSize(int value) => size += value;
  void decreaseSize(int value) => size -= value;
  void multiplySize(int value) => size *= value;
  void divideSize(int value) {
    if (value != 0) {
      size ~/= value; // Integer division
    }
  }

  // Helper method to update edit time
  void updateEditTime() {
    lastEdited = DateTime.now();
  }
}