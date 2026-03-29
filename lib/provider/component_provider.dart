import 'package:flutter/material.dart';
import '../model/component.dart';
import '../service/database_helper.dart';

class ComponentProvider with ChangeNotifier {
  List<Component> _components = [];
  List<Component> get components => _components;
  
  Future<void> loadComponents() async {
    _components = await DatabaseHelper.instance.readAllComponents();
    notifyListeners();
  }

  Future<void> addComponent(String name, int qty, String cat) async {
    final newComp = Component(name: name, quantity: qty, catagory: cat);
    await DatabaseHelper.instance.create(newComp);
    await loadComponents(); //load lai danh sach sau khi them moi
  }
}