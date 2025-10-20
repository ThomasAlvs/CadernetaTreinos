import 'profilescreen.dart';


import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset('assets/images/banner.png'),
          Align(
            alignment: Alignment.bottomLeft,
            child: Image.asset('assets/images/stars.png'),
          ),
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Image.asset('assets/images/logo.png', height: 80),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                     SizedBox(height: 32),
                    const Text(
                      'Sistema de Gestão de Contas',
                      textAlign: TextAlign.center, 
                      style: TextStyle(fontSize: 32)
                      ),
                    TextFormField(
                      decoration: const InputDecoration(
                      label: Text("E-mail")
                    )),
                    TextFormField(
                      obscureText: true,
                      decoration: const InputDecoration(
                      label: Text("Senha")
                    ),),
                    SizedBox(height: 32),
                    ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ProfileScreen()),
                          );
                        },
                      style: const ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Color.fromRGBO(231, 118, 12, 1))
                      ),
                      child: const Text(
                        'Entrar',
                        style: TextStyle(color: Colors.black),
                      )),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}