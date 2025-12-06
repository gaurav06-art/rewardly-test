import 'package:flutter/material.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.local_offer), title: Text('Top Offers'), subtitle: Text('Best deals near you')),
          Divider(),
          ListTile(leading: Icon(Icons.local_pizza), title: Text('Food & Beverages'), subtitle: Text('Nearby restaurants')),
          ListTile(leading: Icon(Icons.checkroom), title: Text('Fashion'), subtitle: Text('Apparel & footwear')),
          ListTile(leading: Icon(Icons.electrical_services), title: Text('Electronics'), subtitle: Text('Gadgets & accessories')),
        ],
      ),
    );
  }
}
