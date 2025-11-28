import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_tile.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> products = [];
  bool loading = true;
  String selectedCategory = 'lanche';

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() {
      loading = true;
    });
    final data = await ApiService.fetchProducts();
    setState(() {
      products = data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) => p.category == selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mange Eats'),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
          }),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ToggleButtons(
              isSelected: [selectedCategory == 'lanche', selectedCategory == 'pizza'],
              onPressed: (index) {
                setState(() {
                  selectedCategory = index == 0 ? 'lanche' : 'pizza';
                });
              },
              children: const [
                Padding(padding: EdgeInsets.all(8), child: Text('Lanches')),
                Padding(padding: EdgeInsets.all(8), child: Text('Pizzas')),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => ProductTile(product: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
