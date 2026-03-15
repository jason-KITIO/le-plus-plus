import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  bool _vibrationEnabled = true;
  bool _notificationsEnabled = true;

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
                    _buildSectionTitle("AUDIO & SENSATIONS"),
                    const SizedBox(height: 10),
                    _buildSwitchTile(
                      icon: Icons.music_note,
                      title: "Musique d'ambiance",
                      value: _musicEnabled,
                      onChanged: (val) => setState(() => _musicEnabled = val),
                    ),
                    _buildSwitchTile(
                      icon: Icons.volume_up,
                      title: "Effets sonores",
                      value: _sfxEnabled,
                      onChanged: (val) => setState(() => _sfxEnabled = val),
                    ),
                    _buildSwitchTile(
                      icon: Icons.vibration,
                      title: "Vibrations haptiques",
                      value: _vibrationEnabled,
                      onChanged: (val) => setState(() => _vibrationEnabled = val),
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("PRÉFÉRENCES"),
                    const SizedBox(height: 10),
                    _buildSwitchTile(
                      icon: Icons.notifications_active_outlined,
                      title: "Notifications Push",
                      value: _notificationsEnabled,
                      onChanged: (val) => setState(() => _notificationsEnabled = val),
                    ),
                    _buildSettingsTile(
                      icon: Icons.language,
                      title: "Langue",
                      trailing: "Français",
                      onTap: () {},
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("INFORMATIONS"),
                    const SizedBox(height: 10),
                    _buildSettingsTile(
                      icon: Icons.info_outline,
                      title: "À propos de Plus Plus",
                      onTap: () {},
                    ),
                    _buildSettingsTile(
                      icon: Icons.description_outlined,
                      title: "Conditions d'utilisation",
                      onTap: () {},
                    ),
                    _buildSettingsTile(
                      icon: Icons.help_outline,
                      title: "Aide & Support",
                      onTap: () {},
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Text(
                        "VERSION 1.0.42 (BETA)",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.2),
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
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
            "Paramètres",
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

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? trailing,
    VoidCallback? onTap,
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
        trailing: trailing != null 
          ? Text(trailing, style: const TextStyle(color: Color(0xFFC5A358), fontWeight: FontWeight.bold))
          : const Icon(Icons.chevron_right, color: Colors.white24),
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
        ),
      ),
    );
  }
}
