import 'package:flutter/material.dart';
import 'package:matbakhi/chef/auth/cheflogin.dart';
import 'package:matbakhi/user/auth/userlogin.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/background.dart';

class Login extends StatelessWidget {
  const  Login({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/chat image.png',
                  width: responsiveWidth(context, 400),
                  height: responsiveHeight(context, 400),
                ),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const UserLogin(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 250, 233, 190),
                    foregroundColor: const Color.fromARGB(255, 72, 39, 14),
                    side: const BorderSide(
                      color: Color.fromARGB(255, 72, 39, 14),
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: const Text(
                    'Login As User',
                    style: TextStyle(
                      color: Color.fromARGB(255, 72, 39, 14),
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChefLogin(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 250, 233, 190),
                    foregroundColor: const Color.fromARGB(255, 72, 39, 14),
                    side: const BorderSide(
                      color: Color.fromARGB(255, 72, 39, 14),
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: const Text(
                    'Login As Chef',
                    style: TextStyle(
                      color: Color.fromARGB(255, 72, 39, 14),
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
