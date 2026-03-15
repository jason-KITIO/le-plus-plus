import 'package:flutter/material.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _twoFactorEnabled = false;
  bool _biometricEnabled = true;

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
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildSectionTitle("IDENTIFIANTS"),
                    const SizedBox(height: 10),
                    _buildSecurityTile(
                      icon: Icons.email_outlined,
                      title: "Adresse Email",
                      subtitle: "votre***@email.com",
                      onTap: () {},
                    ),
                    _buildSecurityTile(
                      icon: Icons.lock_outline,
                      title: "Mot de passe",
                      subtitle: "Modifié il y a 3 mois",
                      onTap: () {},
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("PROTECTION"),
                    const SizedBox(height: 10),
                    _buildSwitchTile(
                      icon: Icons.verified_user_outlined,
                      title: "Double Authentification",
                      value: _twoFactorEnabled,
                      onChanged: (val) => setState(() => _twoFactorEnabled = val),
                    ),
                    _buildSwitchTile(
                      icon: Icons.fingerprint,
                      title: "Biométrie / Face ID",
                      value: _biometricEnabled,
                      onChanged: (val) => setState(() => _biometricEnabled = val),
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("APPAREILS"),
                    const SizedBox(height: 10),
                    _buildSecurityTile(
                      icon: Icons.phone_android,
                      title: "iPhone 13 Pro (Cet appareil)",
                      subtitle: "Paris, France • En ligne",
                      showArrow: false,
                    ),
                    const SizedBox(height: 40),
                    _buildDeleteAccountButton(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFFC5A358)),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          const Text(
            "Sécurité",
            style: TextStyle(
              color: Color(0xFFC5A358),
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
            ),
          ),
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

  Widget _buildSecurityTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFC5A358).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFC5A358), size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)) : null,
        trailing: showArrow ? const Icon(Icons.chevron_right, color: Colors.white24) : null,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFC5A358).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFC5A358), size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFFC5A358),
          activeTrackColor: const Color(0xFFC5A358).withOpacity(0.3),
          inactiveThumbColor: Colors.white24,
          inactiveTrackColor: Colors.white10,
        ),
      ),
    );
  }

  Widget _buildDeleteAccountButton() {
    return TextButton(
      onPressed: () {},
      child: const Text(
        "SUPPRIMER LE COMPTE DÉFINITIVEMENT",
        style: TextStyle(
          color: Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
