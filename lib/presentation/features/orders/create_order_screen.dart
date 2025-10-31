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
  String _searchTerm = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Order'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildClientSelector(),
            const SizedBox(height: 24),
            Text('Add Products to Order', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchTerm = value;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Search Products',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(child: _buildProductSelector()),
            const SizedBox(height: 24),
             _buildOrderSummary(),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No clients found. Please add a client first.');
        }
        final clients = snapshot.data!;
        return DropdownButtonFormField<Client>(
          decoration: const InputDecoration(
            labelText: 'Select a Client',
            border: OutlineInputBorder(),
          ),
          value: _selectedClient,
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
    return StreamBuilder<List<Product>>(
      stream: _productsRepository.getProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No products found. Please add products first.'));
        }

        final filteredProducts = snapshot.data!.where((product) {
          return product.name.toLowerCase().contains(_searchTerm.toLowerCase());
        }).toList();

        if (filteredProducts.isEmpty) {
          return const Center(child: Text('No matching products found.'));
        }

        return ListView.builder(
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                title: Text(product.name),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () => _addProductToOrder(product),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _addProductToOrder(Product product) {
    if (product.id == null || product.id!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: This product has an invalid ID and cannot be added.')),
        );
      }
      return;
    }

    setState(() {
      final existingItemIndex =
          _lineItems.indexWhere((item) => item.productId == product.id);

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
          productId: product.id!,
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
    setState((){});
  }

  Widget _buildOrderSummary() {
    if (_lineItems.isEmpty) {
      return const Center(child: Text('Your order is empty.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Summary', style: Theme.of(context).textTheme.headlineSmall),
        const Divider(),
        ..._lineItems.map((item) => ListTile(
              title: Text(item.productName),
              subtitle: Text('Quantity: ${item.quantity}'),
              trailing: Text('\$${(item.quantity * item.unitPrice).toStringAsFixed(2)}'),
            )),
        const Divider(),
        Align(
          alignment: Alignment.centerRight,
          child: Text('Total: \$${_totalAmount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _placeOrder() {
    final client = _selectedClient;
    if (client == null || client.id == null || client.id!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a valid client.')),
        );
      }
      return;
    }

    if (_lineItems.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one item to the order.')),
        );
      }
      return;
    }

    final newOrder = Order(
      clientId: client.id!,
      clientName: client.name,
      orderDate: DateTime.now(),
      lineItems: _lineItems,
      totalAmount: _totalAmount,
      status: 'Pending',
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
