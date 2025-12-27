import 'package:flutter/material.dart';
import '../services/db_service.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    String inputEmail = _emailController.text.trim();
    String inputPassword = _passwordController.text.trim();

    if (inputEmail.isEmpty || inputPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha e-mail e senha.')));
      return;
    }

    setState(() { _isLoading = true; });
    
    // Simula delay
    await Future.delayed(const Duration(seconds: 2));

    // 1. Verifica se é o Admin Padrão
    bool isAdmin = (inputEmail == 'admin' && inputPassword == '1234');

    // 2. Verifica no Banco se o perfil salvo tem esse e-mail
    // (Lógica simplificada: Se o e-mail bater com o do perfil, aceita qualquer senha '1234' ou a que digitou)
    bool isUserFound = await DBService().validateUser(inputEmail, inputPassword);

    if (isAdmin || isUserFound) {
      await DBService().saveLoginState(true);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
      }
    } else {
      if (mounted) {
        setState(() { _isLoading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login inválido! Use o e-mail cadastrado ou admin/1234.'),
            backgroundColor: Colors.red,
          )
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.newspaper, size: 100, color: Theme.of(context).primaryColor),
              const SizedBox(height: 20),
              Text('Brasil News', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Fique informado sobre o Brasil.'),
              
              const SizedBox(height: 40),
              
              // CAMPO DE E-MAIL
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-mail', 
                  hintText: 'exemplo@email.com', 
                  border: OutlineInputBorder(), 
                  prefixIcon: Icon(Icons.email_outlined)
                ),
              ),
              
              const SizedBox(height: 20),
              
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha', 
                  hintText: '••••••', 
                  border: OutlineInputBorder(), 
                  prefixIcon: Icon(Icons.lock_outline)
                ),
              ),
              
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white),
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text('ENTRAR', style: TextStyle(fontSize: 18)),
                ),
              ),
              
              const SizedBox(height: 20),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Não tem uma conta? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen()));
                    },
                    child: Text(
                      "Cadastre-se",
                      style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}