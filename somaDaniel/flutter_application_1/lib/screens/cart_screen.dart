import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bag_provider.dart';
import '../models/address.dart';
import '../services/viacep_service.dart';
import 'confirm_order_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cepC = TextEditingController();
  bool _loadingAddress = false;
  String? _addrError;

  Future<void> _checkCep(BagProvider bag) async {
    setState(() {
      _loadingAddress = true;
      _addrError = null;
    });
    final addr = await ViaCepService.fetchAddress(_cepC.text.trim());
    setState(() {
      _loadingAddress = false;
    });
    if (addr == null) {
      setState(() {
        _addrError = 'CEP inválido';
      });
    } else {
      // ask number/complement maybe via dialog:
      final number = await showDialog<String?>(
        context: context,
        builder: (ctx) {
          final ctrl = TextEditingController();
          return AlertDialog(
            title: const Text('Número da residência'),
            content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Número')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Cancelar')),
              TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Ok')),
            ],
          );
        },
      );
      final withNumber = Address(
        cep: addr.cep,
        street: addr.street,
        neighborhood: addr.neighborhood,
        city: addr.city,
        state: addr.state,
        number: number ?? '',
      );
      bag.setAddress(withNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bag = Provider.of<BagProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Carrinho')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: bag.items.map((item) {
                  return ListTile(
                    title: Text(item.product.name),
                    subtitle: Text('R\$ ${item.product.price.toStringAsFixed(2)} x ${item.quantity} = R\$ ${item.total.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.remove), onPressed: () => bag.changeQuantity(item.product.id, item.quantity - 1)),
                        IconButton(icon: const Icon(Icons.add), onPressed: () => bag.changeQuantity(item.product.id, item.quantity + 1)),
                        IconButton(icon: const Icon(Icons.delete), onPressed: () => bag.remove(item.product.id)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            TextField(controller: _cepC, decoration: const InputDecoration(labelText: 'CEP')),
            const SizedBox(height: 8),
            if (_addrError != null) Text(_addrError!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: _loadingAddress ? null : () => _checkCep(bag),
              child: _loadingAddress ? const CircularProgressIndicator() : const Text('Buscar endereço (ViaCEP)'),
            ),
            const SizedBox(height: 8),
            if (bag.deliveryAddress != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Endereço: ${bag.deliveryAddress!.street}, ${bag.deliveryAddress!.number}'),
                  Text('${bag.deliveryAddress!.neighborhood} - ${bag.deliveryAddress!.city}/${bag.deliveryAddress!.state}'),
                ],
              ),
            const SizedBox(height: 8),
            Text('Subtotal: R\$ ${bag.subtotal.toStringAsFixed(2)}'),
            Text('Taxa entrega: R\$ ${bag.deliveryFee().toStringAsFixed(2)}'),
            Text('Total: R\$ ${bag.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: bag.items.isEmpty || bag.deliveryAddress == null
                  ? null
                  : () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ConfirmOrderScreen()));
                    },
              child: const Text('Confirmar pedido'),
            )
          ],
        ),
      ),
    );
  }
}
