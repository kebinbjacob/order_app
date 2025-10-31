import 'package:flutter/material.dart';
import '../../../data/models/client.dart';
import '../../../data/models/order.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/clients_repository.dart';
import '../../../data/repositories/orders_repository.dart';
import '../../../data/repositories/products_repository.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final OrdersRepository _ordersRepository = OrdersRepository();
  final ClientsRepository _clientsRepository = ClientsRepository();
  final ProductsRepository _productsRepository = ProductsRepository();

  Client? _selectedClient;
  final List<LineItem> _lineItems = [];
  double _totalAmount = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Order'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildClientSelector(),
            const SizedBox(height: 24),
            _buildProductSelector(),
            const SizedBox(height: 24),
            _buildOrderSummary(),
            const Spacer(),
            ElevatedButton(
              onPressed: _placeOrder,
              child: const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientSelector() {
    return StreamBuilder<List<Client>>(
      stream: _clientsRepository.getClients(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final clients = snapshot.data!;
        return DropdownButtonFormField<Client>(
          hint: const Text('Select a Client'),
          onChanged: (client) {
            setState(() {
              _selectedClient = client;
            });
          },
          items: clients.map((client) {
            return DropdownMenuItem(
              value: client,
              child: Text(client.name),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildProductSelector() {
    return Expanded(
      child: StreamBuilder<List<Product>>(
        stream: _productsRepository.getProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product.name),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () => _addProductToOrder(product),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _addProductToOrder(Product product) {
    // For simplicity, we add one at a time. A more complex UI could have a quantity selector.
    final existingItemIndex =
        _lineItems.indexWhere((item) => item.productId == product.id);

    setState(() {
      if (existingItemIndex != -1) {
        final existingItem = _lineItems[existingItemIndex];
        _lineItems[existingItemIndex] = LineItem(
          productId: existingItem.productId,
          productName: existingItem.productName,
          quantity: existingItem.quantity + 1,
          unitPrice: existingItem.unitPrice,
        );
      } else {
        _lineItems.add(LineItem(
          productId: product.id,
          productName: product.name,
          quantity: 1,
          unitPrice: product.price.toDouble(),
        ));
      }
      _calculateTotal();
    });
  }

  void _calculateTotal() {
    _totalAmount = _lineItems.fold(
        0.0, (sum, item) => sum + (item.quantity * item.unitPrice));
  }

  Widget _buildOrderSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Summary',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        ..._lineItems.map((item) =>
            Text('${item.productName} x${item.quantity} - \$${(item.quantity * item.unitPrice).toStringAsFixed(2)}')),
        const SizedBox(height: 8),
        Text('Total: \$${_totalAmount.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  void _placeOrder() {
    if (_selectedClient == null || _lineItems.isEmpty) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a client and add items to the order.')),
        );
      }
      return;
    }

    final newOrder = Order(
      clientId: _selectedClient!.id!,
      clientName: _selectedClient!.name,
      orderDate: DateTime.now(),
      lineItems: _lineItems,
      totalAmount: _totalAmount,
    );

    _ordersRepository.addOrder(newOrder).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully!')),
        );
        Navigator.of(context).pop();
      }
    }).catchError((error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $error')),
        );
      }
    });
  }
}
