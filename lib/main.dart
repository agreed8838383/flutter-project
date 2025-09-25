import 'package:flutter/material.dart';


/// Simple models
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
  });
}
class CartItem {
  final String id;
  final Product product;
  int quantity;

  CartItem({required this.id, required this.product, this.quantity = 1});
}

class Order {
  final String id;
  final List<CartItem> items;
  final DateTime date;

  Order({required this.id, required this.items, required this.date});
}
final List<Product> kProducts = [
  Product(
      id: 'p1',
      title: 'T-Shirt',
      description: 'Comfortable cotton T-Shirt',
      price: 15.0,
      category: 'Clothes'),
  Product(
      id: 'p2',
      title: 'Sneakers',
      description: 'Running sneakers',
      price: 60.0,
      category: 'Shoes'),
  Product(
      id: 'p3',
      title: 'Headphones',
      description: 'Wireless headphones',
      price: 45.0,
      category: 'Electronics'),
  Product(
      id: 'p4',
      title: 'Novel Book',
      description: 'Interesting story novel',
      price: 12.5,
      category: 'Books'),
  Product(
      id: 'p5',
      title: 'Jacket',
      description: 'Warm winter jacket',
      price: 80.0,
      category: 'Clothes'),
  Product(
      id: 'p6',
      title: 'Smartwatch',
      description: 'Track steps and notifications',
      price: 120.0,
      category: 'Electronics'),
  Product(
      id: 'p7',
      title: 'Sandals',
      description: 'Comfortable summer sandals',
      price: 25.0,
      category: 'Shoes'),
  Product(
      id: 'p8',
      title: 'Notebook',
      description: 'A5 notebook for notes',
      price: 5.0,
      category: 'Books'),
];
// App state: cart & orders using ValueNotifier so widgets can listen
final ValueNotifier<List<CartItem>> cartNotifier = ValueNotifier<List<CartItem>>([]);
final ValueNotifier<List<Order>> ordersNotifier = ValueNotifier<List<Order>>([]);


// Helper functions
void addToCart(Product product) {
  final list = cartNotifier.value;
  final index = list.indexWhere((c) => c.product.id == product.id);
  if (index >= 0) {
    list[index].quantity += 1;
  } else {
    list.add(CartItem(id: DateTime.now().millisecondsSinceEpoch.toString(), product: product));
  }
  cartNotifier.value = List<CartItem>.from(list);
}

void removeFromCart(String cartItemId) {
  final list = cartNotifier.value.where((c) => c.id != cartItemId).toList();
  cartNotifier.value = list;
}

void clearCart() {
  cartNotifier.value = [];
}

double cartTotal() {
  return cartNotifier.value.fold(0.0, (sum, item) => sum + item.product.price * item.quantity);
}

void placeOrder() {
  final items = cartNotifier.value.map((c) => CartItem(id: c.id, product: c.product, quantity: c.quantity)).toList();
  if (items.isEmpty) return;
  final order = Order(id: DateTime.now().millisecondsSinceEpoch.toString(), items: items, date: DateTime.now());
  final list = ordersNotifier.value;
  list.insert(0, order);
  ordersNotifier.value = List<Order>.from(list);
  clearCart();
}

class MyStoreApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Store',
      theme: ThemeData(primarySwatch: Colors.indigo),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/products': (context) => ProductsPage(),
        '/productDetail': (context) => ProductDetailPage(),
        '/cart': (context) => CartPage(),
        '/orders': (context) => OrdersPage(),
        '/about': (context) => AboutPage(),
      },
    );
  }
}
// Login Page (fake, local)
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  String error = '';

  void _login() {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text;
    if (user.isEmpty || pass.isEmpty) {
      setState(() => error = 'Please enter username & password');
      return;
    }
    // fake login: accept any non-empty
    Navigator.pushReplacementNamed(context, '/home', arguments: {'username': user});
  }
  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login - My Store'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _userCtrl, decoration: InputDecoration(labelText: 'Username')),
            SizedBox(height: 8),
            TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            SizedBox(height: 12),
            ElevatedButton(onPressed: _login, child: Text('Login')),
            SizedBox(height: 8),
            if (error.isNotEmpty) Text(error, style: TextStyle(color: Colors.red)),
            Spacer(),
            Text('This is a demo app for university assignment.', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
// Home Page
class HomePage extends StatelessWidget {
  final List<String> categories = ['Clothes', 'Electronics', 'Books', 'Shoes'];

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final username = args != null ? args['username'] ?? 'Student' : 'Student';
    return Scaffold(
        appBar: AppBar(

            title: Text('Welcome, $username'),
            actions: [
        IconButton(
        icon: Icon(Icons.shopping_cart),
      onPressed: () => Navigator.pushNamed(context, '/cart'),
    ),
    IconButton(
    icon: Icon(Icons.list_alt),
    onPressed: () => Navigator.pushNamed(context, '/orders'),
    ),

    IconButton(
    icon: Icon(Icons.info_outline),
    onPressed: () => Navigator.pushNamed(context, '/about'),
    ),
            ],
        ),
        body: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
                children: [
                Text('Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final cat = categories[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/products', arguments: {'category': cat});
                  },
                  child: Container(
                    width: 160,
                    decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text(cat, style: TextStyle(fontSize: 18))),
                  ),
                );
              },
            ),
          ),
                  SizedBox(height: 16),
                  Expanded(
                    child: ProductsPreview(),
                  ),
                ],
            ),
        ),
    );
  }
}
class ProductsPreview extends StatelessWidget {
@override
Widget build(BuildContext context) {
  final sample = kProducts.take(4).toList();
  return GridView.builder(
    itemCount: sample.length,
    padding: EdgeInsets.zero,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3/4, crossAxisSpacing: 8, mainAxisSpacing: 8),
    itemBuilder: (ctx, i) {
      final p = sample[i];
      return ProductCard(product: p);
    },
  );
}
}

class ProductCard extends StatelessWidget {
  final Product product;
  ProductCard({required this.product});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(
              context, '/productDetail', arguments: {'product': product}),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Icon(Icons.shopping_bag, size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(children: [
                Text(product.title,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('\$${product.price.toStringAsFixed(2)}'),
                SizedBox(height: 6),
                ElevatedButton(
                  onPressed: () {
                    addToCart(product);
                    final snack = SnackBar(content: Text('${product
                        .title} added to cart'));
                    ScaffoldMessenger.of(context).showSnackBar(snack);
                  },
                  child: Text('Add'),
                )
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
    class ProductsPage extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? category = args != null ? args['category'] as String? : null;
    final products = category == null ? kProducts : kProducts.where((p) => p.category == category).toList();



    return Scaffold(
      appBar: AppBar(title: Text(category == null ? 'Products' : 'Products - $category')),
      body: GridView.builder(
        padding: EdgeInsets.all(12),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3/4, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemBuilder: (ctx, i) {
          return ProductCard(product: products[i]);
        },
      ),
    );
    }
    }

// -----------------------------
// Product Detail
class ProductDetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final Product product = args['product'] as Product;
    return Scaffold(
        appBar: AppBar(title: Text(product.title)),
        body: ListView(
            padding: EdgeInsets.all(16),
            children: [
            Container(
          height: 220,
          decoration: BoxDecoration(color: Colors.indigo.shade100, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Icon(Icons.image, size: 80)),
        ),

    SizedBox(height: 12),
    Text(product.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    SizedBox(height: 8),
    Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(fontSize: 18)),
    SizedBox(height: 12),
    Text(product.description),
    SizedBox(height: 16),
    Row(
    children: [
    Expanded(
    child: ElevatedButton(
    onPressed: () {
    addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to cart')));
    },

    child: Text('Add to cart'),
    ),
    ),
    SizedBox(width: 8),
    OutlinedButton(
    onPressed: () => Navigator.pushNamed(context, '/cart'),
    child: Text('Go to cart'),
    ),
    ],
    ),
    ],
    ),
    );
  }
}

// -----------------------------
// Cart Page
class CartPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Your Cart'),
        ),
        body: ValueListenableBuilder<List<CartItem>>(
            valueListenable: cartNotifier,
            builder: (context, cart, _) {
              if (cart.isEmpty) {
                return Center(child: Text('Cart is empty'));
              }
              return Column(
                  children: [
                  Expanded(
                  child: ListView.separated(
              itemCount: cart.length,
                  separatorBuilder: (_, __) => Divider(),
                  itemBuilder: (ctx, i) {
                    final item = cart[i];
                    return ListTile(
                        leading: CircleAvatar(child: Icon(Icons.shopping_bag)),
                        title: Text(item.product.title),
                        subtitle: Text('Qty: ${item.quantity}  ·  \$${(item.product.price * item.quantity).toStringAsFixed(2)}'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                        icon: Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (item.quantity > 1) {
                            item.quantity -= 1;
                            cartNotifier.value = List<CartItem>.from(cart);
                          }
                          else {
                            removeFromCart(item.id);
                          }
                        },
                    ),
                          IconButton(
                            icon: Icon(Icons.add_circle_outline),
                            onPressed: () {
                              item.quantity += 1;
                              cartNotifier.value = List<CartItem>.from(cart);
                            },
                          ),
                        ]),
                    );
                  },
              ),
              ),
              Padding(
              padding: EdgeInsets.all(12),
              child: Column(
              children: [
              Text('Total: \$${cartTotal().toStringAsFixed(2)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Row(
              children: [
              Expanded(
              child: ElevatedButton(
              onPressed: () {
              placeOrder();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order placed')));
              Navigator.pushReplacementNamed(context, '/orders');
              },

              child: Text('Place Order'),
              ),
              ),
                SizedBox(width: 8),
                OutlinedButton(
                  onPressed: clearCart,
                  child: Text('Clear Cart'),
                ),
              ],
              ),
              ],
              ),
              ),
                  ],
              );
            },
        ),
    );
  }
}
// -----------------------------
// Orders Page
class OrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar
          (
          title: Text('Orders'),
        ),
        body: ValueListenableBuilder<List<Order>>(
            valueListenable: ordersNotifier,
            builder: (context, orders, _) {
              if (orders.isEmpty) {
                return Center(child: Text('No orders yet'));
              }

              return ListView.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => Divider(),
                  itemBuilder: (ctx, i) {
                    final o = orders[i];
                    return ExpansionTile(
                      leading: Icon(Icons.receipt_long),
                      title: Text('Order ${o.id}'),
                      subtitle: Text('${o.date.toLocal()}'),
                      children: o.items.map((ci) => ListTile(title: Text(ci.product.title), subtitle: Text('x${ci.quantity}'))).toList(),
                    );
                  },
              );
            },
        ),
    );
  }

// -----------------------------
// About Page
  class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
  return Scaffold(
  appBar: AppBar(
  title: Text('About'),
  ),

  body: Padding(
  padding: EdgeInsets.all(16),
  child: Column(
  children: [

  Text('My Store App (Demo)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
  SizedBox(height: 12),
  Text('This is a single-file Flutter demo app made for a university assignment. It contains basic e-commerce features: products, cart, orders and simple navigation.'),
  SizedBox(height: 20),
  Text('Student: YOUR_NAME_HERE'),
  SizedBox(height: 6),
  Text('Course: Flutter / Mobile Development'),
  Spacer(),
  ElevatedButton(
  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
  child: Text('Logout'),
  ),
  ],
  ),
  ),
  );
  }
  }