import 'package:budget_app/finance/category.dart';
import 'package:budget_app/finance/transaction.dart';
import 'package:budget_app/screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    
  }

  Widget _buildPieChart() {
    return SizedBox(
      height: 250,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: 50, 
              title: 'Revenus',
              color: Colors.green,
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: 50, 
              title: 'Dépenses',
              color: Colors.red,
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
          centerSpaceRadius: 40,
          sectionsSpace: 2,
        ),
      ),
    );
  }

  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Répartition Revenus / Dépenses",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            _buildPieChart(),
          ],
        ),
      ),
      const AddTransactionScreen(),
      const CategoriesScreen(),
    ];

    return Scaffold(
      appBar:
          _selectedIndex == 0
              ? AppBar(
                title: const Text("Budget App"),
                backgroundColor: Colors.purple,
                centerTitle: true,
              )
              : null,
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: "Transactions",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: "Historique",
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => logout(context),
        tooltip: "Se déconnecter",
        backgroundColor: Colors.purple,
        child: const Icon(Icons.logout, color: Colors.white),
      ),
    );
  }
}
