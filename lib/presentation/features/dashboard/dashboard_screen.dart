import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animations/animations.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../products/products_screen.dart';
import '../orders/orders_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const crossAxisCount = 2;
    const crossAxisSpacing = 16.0;
    const mainAxisSpacing = 16.0;
    final itemWidth = (screenWidth - (crossAxisCount + 1) * crossAxisSpacing) / crossAxisCount;
    final itemHeight = itemWidth * 1.2;

    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Manage Products',
        'icon': Icons.inventory_2_outlined,
        'color': Colors.purple.shade300,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductsScreen())),
      },
      {
        'title': 'Manage Orders',
        'icon': Icons.receipt_long_outlined,
        'color': Colors.orange.shade300,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersScreen())),
      },
      // Add more menu items here
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.oswald(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background_texture.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: AnimationLimiter(
          child: GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
              childAspectRatio: itemWidth / itemHeight,
            ),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 375),
                columnCount: crossAxisCount,
                child: ScaleAnimation(
                  child: FadeInAnimation(
                    child: _buildDashboardCard(
                      context,
                      title: item['title']!,
                      icon: item['icon']!,
                      color: item['color']!,
                      onTap: item['onTap']!,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 500),
      openBuilder: (context, _) => ProductsScreen(), // This should be dynamic based on the item
      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      closedElevation: 8.0,
      closedBuilder: (context, openContainer) {
        return InkWell(
          onTap: onTap, // We still need this for the navigation logic
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 48, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
