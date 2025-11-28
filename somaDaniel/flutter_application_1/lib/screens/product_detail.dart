import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/bag_provider.dart';

class ProductDetail extends StatefulWidget {
  final Product product;
  const ProductDetail({super.key, required this.product});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final bag = Provider.of<BagProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (widget.product.imageUrl.isNotEmpty) Image.network(widget.product.imageUrl, height: 200),
            Text(widget.product.description),
            const SizedBox(height: 8),
            Text('R\$ ${widget.product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(onPressed: () => setState(() { if (qty>1) qty--; }), icon: const Icon(Icons.remove)),
                Text(qty.toString()),
                IconButton(onPressed: () => setState(() { qty++; }), icon: const Icon(Icons.add)),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    for (var i=0;i<qty;i++) bag.add(widget.product);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adicionado ao carrinho')));
                  },
                  child: const Text('Adicionar'),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

