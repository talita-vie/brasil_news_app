import 'dart:io';
import 'package:flutter/material.dart';
import '../theme_controller.dart';
import '../services/db_service.dart';
import 'login_screen.dart';
import 'history_screen.dart';
import 'edit_profile_screen.dart';

class ProfileSheet extends StatefulWidget {
  const ProfileSheet({super.key});

  @override
  State<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<ProfileSheet> {
  bool isDarkMode = ThemeController().isDarkNotifier.value;
  Map<String, dynamic> userData = {'name': 'Carregando...', 'email': '...', 'photoPath': ''};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final data = await DBService().getProfile();
    if (mounted) {
      setState(() {
        userData = data;
      });
    }
  }

  void _logout() async {
    await DBService().saveLoginState(false);
    if (mounted) {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lógica para exibir imagem (Arquivo ou Rede)
    ImageProvider avatarImage;
    String path = userData['photoPath'] ?? '';
    if (path.isNotEmpty) {
      if (path.startsWith('http')) {
        avatarImage = NetworkImage(path);
      } else {
        avatarImage = FileImage(File(path));
      }
    } else {
      avatarImage = const NetworkImage('https://i.pravatar.cc/150?img=12');
    }

    return Container(
      decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(25))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(margin: const EdgeInsets.only(top: 12, bottom: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
          
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  CircleAvatar(radius: 40, backgroundImage: avatarImage),
                  const SizedBox(height: 10),
                  Text(userData['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(userData['email'], style: TextStyle(color: Colors.grey[600], fontSize: 14)),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(gradient: LinearGradient(colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Histórico de Leitura", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 5),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Theme.of(context).primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0), minimumSize: const Size(0, 36)),
                                child: const Text("Visualizar"),
                              )
                            ],
                          ),
                        ),
                        const Icon(Icons.history_edu, color: Colors.white, size: 40),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  _buildSectionHeader("Configurações da Conta"),
                  _buildListTile(
                    icon: Icons.person_outline, title: "Editar Perfil", subtitle: "Alterar nome e foto", color: Colors.blue,
                    onTap: () {
                       Navigator.pop(context);
                       Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen())).then((_) => _loadUserData()); // Recarrega ao voltar
                    },
                  ),

                  const SizedBox(height: 20),
                  _buildSectionHeader("Preferências"),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text("Modo Escuro", style: TextStyle(fontWeight: FontWeight.w600)), secondary: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.dark_mode, color: Colors.purple, size: 20)), value: isDarkMode, onChanged: (val) { setState(() => isDarkMode = val); ThemeController().toggleTheme(val); }),
                  const Divider(),
                  _buildListTile(icon: Icons.logout, title: "Sair da Conta", subtitle: "", color: Colors.red, isDanger: true, onTap: _logout),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  // (Widgets auxiliares _buildSectionHeader e _buildListTile mantidos iguais ao anterior)
  Widget _buildSectionHeader(String title) {
    return Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(title, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 13))));
  }
  Widget _buildListTile({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap, bool isDanger = false}) {
    return ListTile(contentPadding: EdgeInsets.zero, onTap: onTap, leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)), title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDanger ? Colors.red : Theme.of(context).textTheme.bodyLarge?.color)), subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)) : null, trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey));
  }
}