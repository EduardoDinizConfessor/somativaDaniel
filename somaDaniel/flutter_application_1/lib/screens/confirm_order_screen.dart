import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bag_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class ConfirmOrderScreen extends StatefulWidget {
  const ConfirmOrderScreen({super.key});

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  bool _sending = false;
  String? _msg;

  Future<void> _sendOrder(BuildContext context) async {
    final bag = Provider.of<BagProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated || bag.deliveryAddress == null) {
      setState(() { _msg = 'Usuário não autenticado ou endereço inválido.'; });
      return;
    }
    setState(() { _sending = true; _msg = null; });
    final order = {
      'items': bag.items.map((i) => {'product_id': i.product.id, 'quantity': i.quantity}).toList(),
      'subtotal': bag.subtotal,
      'delivery_fee': bag.deliveryFee(),
      'total': bag.total,
      'address': {
        'cep': bag.deliveryAddress!.cep,
        'street': bag.deliveryAddress!.street,
        'number': bag.deliveryAddress!.number,
        'neighborhood': bag.deliveryAddress!.neighborhood,
        'city': bag.deliveryAddress!.city,
        'state': bag.deliveryAddress!.state,
      }
    };
    final success = await ApiService.sendOrder(auth.token!, order);
    setState(() { _sending = false; });
    if (success) {
      Provider.of<BagProvider>(context, listen: false).clear();
      setState(() { _msg = 'Pedido enviado com sucesso!'; });
    } else {
      setState(() { _msg = 'Falha ao enviar pedido.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bag = Provider.of<BagProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar Pedido')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  ...bag.items.map((i) => ListTile(
                    title: Text(i.product.name),
                    trailing: Text('x${i.quantity} - R\$ ${i.total.toStringAsFixed(2)}'),
                  )),
                  const Divider(),
                  Text('Subtotal: R\$ ${bag.subtotal.toStringAsFixed(2)}'),
                  Text('Taxa de entrega: R\$ ${bag.deliveryFee().toStringAsFixed(2)}'),
                  Text('Total: R\$ ${bag.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  if (bag.deliveryAddress != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Endereço: ${bag.deliveryAddress!.street}, ${bag.deliveryAddress!.number}'),
                        Text('${bag.deliveryAddress!.neighborhood} - ${bag.deliveryAddress!.city}/${bag.deliveryAddress!.state}'),
                        Text('CEP: ${bag.deliveryAddress!.cep}'),
                      ],
                    ),
                  const SizedBox(height: 12),
                  if (_msg != null) Text(_msg!, style: const TextStyle(color: Colors.green)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _sending ? null : () => _sendOrder(context),
              child: _sending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Enviar Pedido', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
