import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/products_repository.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductsRepository _productsRepository = ProductsRepository();
  bool _geminiTermsAccepted = false;
  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _loadTermsAcceptance();
    _searchController.addListener(() {
      setState(() {
        _searchTerm = _searchController.text;
      });
    });
  }

  Future<void> _loadTermsAcceptance() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _geminiTermsAccepted = prefs.getBool('gemini_terms_accepted') ?? false;
    });
  }

  Future<void> _setTermsAcceptance(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('gemini_terms_accepted', value);
    setState(() {
      _geminiTermsAccepted = value;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background_texture.png'),
            repeat: ImageRepeat.repeat,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search Products...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Product>>(
                stream: _productsRepository.getProducts(searchTerm: _searchTerm),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }
                  final products = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        elevation: 4.0,
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          title: Text(
                            product.name,
                            style: GoogleFonts.oswald(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SKU: ${product.sku} - Unit: ${product.unit}',
                                style: GoogleFonts.roboto(),
                              ),
                              if (product.description != null &&
                                  product.description!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    product.description!,
                                    style: GoogleFonts.roboto(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: GoogleFonts.roboto(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 8.0,
        highlightElevation: 12.0,
        shape: const CircleBorder(),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withAlpha(120),
                spreadRadius: 3,
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final skuController = TextEditingController();
    final nameController = TextEditingController();
    final unitController = TextEditingController();
    final priceController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add New Product'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                        controller: skuController,
                        decoration: const InputDecoration(labelText: 'SKU')),
                    TextField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Name')),
                    TextField(
                        controller: unitController,
                        decoration: const InputDecoration(labelText: 'Unit')),
                    TextField(
                        controller: priceController,
                        decoration: const InputDecoration(labelText: 'Price'),
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (!_geminiTermsAccepted) {
                          final accepted = await _showTermsDialog(context);
                          if (accepted ?? false) {
                            await _setTermsAcceptance(true);
                            await _generateDescription(nameController.text, descriptionController, setState);
                          } else {
                            return;
                          }
                        } else {
                          await _generateDescription(nameController.text, descriptionController, setState);
                        }
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate with AI'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final newProduct = Product(
                      sku: skuController.text,
                      name: nameController.text,
                      unit: unitController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      description: descriptionController.text,
                      id: '',
                    );
                    _productsRepository.addProduct(newProduct);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _generateDescription(
      String productName, TextEditingController controller, StateSetter setState) async {
    final model =
        FirebaseGenerativeAI.instance.generativeModel(model: 'gemini-1.5-flash');
    final prompt =
        'Generate a compelling, short product description for a product named "$productName". Focus on its key benefits and target audience. Keep it under 50 words.';
    final response = await model.generateContent([Content.text(prompt)]);
    setState(() {
      controller.text = response.text ?? '';
    });
  }

  Future<bool?> _showTermsDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Terms of Service'),
          content: SingleChildScrollView(
            child: RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: <TextSpan>[
                  const TextSpan(
                      text: 'Please review and agree to the Generative AI Terms of Service before using this feature. By clicking "Agree", you acknowledge that you have read and agree to be bound by the terms. Your use of this feature is subject to the terms at the following link: '),
                  TextSpan(
                    text: 'https://support.google.com/firebase/answer/14386422?hl=en',
                    style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        final Uri url = Uri.parse('https://support.google.com/firebase/answer/14386422?hl=en');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url);
                        }
                      },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            ElevatedButton(
              child: const Text('Agree'),
              onPressed: () {
                Navigator.of(content).pop(true);
              },
            ),
          ],
        );
      },
    );
  }
}
