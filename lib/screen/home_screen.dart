import 'package:flutter/material.dart';
import '../provider/component_provider.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    //goi fetch data khi mo app
    Future.microtask(() =>
      context.read<ComponentProvider>().loadComponents()  
    );

    return Scaffold(
      appBar: AppBar(title: Text("Kho Linh Kien")),
      body: Consumer<ComponentProvider>(
        builder: (context, provider, child){
          return ListView.builder(
            itemCount: provider.components.length,
            itemBuilder: (context, index) {
              final item = provider.components[index];
              return ListTile(
                title: Text(item.name),
                subtitle: Text("Số lượng: ${item.quantity}"),
                trailing: Text("SL : ${item.catagory}"),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          //logic mo form o day
          context.read<ComponentProvider>().addComponent('Điện Trở 1k', 100, 'passive');
        },
        child: Icon(Icons.add),
      ),
    );
  }
}