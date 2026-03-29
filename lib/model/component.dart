class Component {
  final int? id;
  final String name;
  final int quantity;
  final String catagory;

  Component({
    this.id,
    required this.name,
    required this.quantity,
    required this.catagory,
  });

  // Convert a Component into a Map. The keys must correspond to the names of the 
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'catagory': catagory,
    };
  }

  //chuyen tu map (DB) nguoc lai thanh object
  factory Component.fromMap(Map<String, dynamic> map) {
    return Component(
      id: map['id'],
      name: map['name'],
      quantity: map['quantity'],
      catagory: map['catagory'],
    );
  }
}
