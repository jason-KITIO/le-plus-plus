import 'package:flutter/material.dart';
import '../../components/bottom_navbar.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F0C),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/Background Layer_ Felt Texture & Lighting.png'),
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildCurrencyBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    _buildSectionTitle("OFFRES SPÉCIALES"),
                    const SizedBox(height: 15),
                    _buildSpecialOffer(),
                    const SizedBox(height: 30),
                    _buildSectionTitle("PAQUETS DE JETONS"),
                    const SizedBox(height: 15),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 0.8,
                      children: [
                        _buildShopItem("Petit Sac", "5,000", "0.99€", Icons.wallet),
                        _buildShopItem("Coffre Moyen", "25,000", "4.99€", Icons.inventory_2),
                        _buildShopItem("Gros Lot", "100,000", "14.99€", Icons.monetization_on),
                        _buildShopItem("Fortune", "500,000", "49.99€", Icons.account_balance),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("INSIGNES UNIQUES"),
                    const SizedBox(height: 15),
                    _buildInsigniaSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const BottomNavbar(currentIndex: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.all(25.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "Boutique",
          style: TextStyle(
            color: Color(0xFFC5A358),
            fontSize: 34,
            fontWeight: FontWeight.bold,
            fontFamily: 'Serif',
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFC5A358).withOpacity(0.3)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.monetization_on, color: Color(0xFFC5A358), size: 24),
          SizedBox(width: 10),
          Text(
            "12,500",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 15),
          Icon(Icons.add_circle, color: Color(0xFFC5A358), size: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFFC5A358),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildSpecialOffer() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4E342E), Color(0xFF1A0F0C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC5A358), width: 1.5),
        boxShadow: [
          BoxShadow(color: const Color(0xFFC5A358).withOpacity(0.2), blurRadius: 10),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.stars, size: 150, color: const Color(0xFFC5A358).withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "PACK DE BIENVENUE",
                  style: TextStyle(color: Color(0xFFC5A358), fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 5),
                const Text(
                  "50,000 Jetons + Insigne Or Exclusive",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC5A358),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("2.99€ - OBTENIR", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopItem(String title, String amount, String price, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFC5A358), size: 40),
          const SizedBox(height: 10),
          Text(
            amount,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              price,
              style: const TextStyle(color: Color(0xFFC5A358), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsigniaSection() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 15),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.2),
              border: Border.all(color: const Color(0xFFC5A358).withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                "#0${index + 1}",
                style: const TextStyle(color: Color(0xFFC5A358), fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          );
        },
      ),
    );
  }
}
