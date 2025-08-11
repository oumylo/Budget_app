import 'package:flutter/material.dart';

class BudgetItem {
  final String categorie;
  final double montantAlloue;
  final double montantDepense;

  BudgetItem({
    required this.categorie,
    required this.montantAlloue,
    required this.montantDepense,
  });
}

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  _BudgetScreenState createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  DateTime _selectedMonth = DateTime.now();


  final List<BudgetItem> budgetItems = [
    BudgetItem(
      categorie: 'Nourriture',
      montantAlloue: 300,
      montantDepense: 150,
    ),
    BudgetItem(categorie: 'Transport', montantAlloue: 150, montantDepense: 70),
    BudgetItem(categorie: 'Loisirs', montantAlloue: 200, montantDepense: 120),
  ];

  Future<void> _selectMonth(BuildContext context) async {
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      selectableDayPredicate:
          (date) =>
              date.day ==
              1, 
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String monthYear = "${_selectedMonth.month}/${_selectedMonth.year}";
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget'),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Vue mensuelle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Mois: $monthYear",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today, color: Colors.purple),
                  onPressed: () => _selectMonth(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Budget global',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
           
            Expanded(
              child: ListView.builder(
                itemCount: budgetItems.length,
                itemBuilder: (context, index) {
                  final item = budgetItems[index];
                  final double progress =
                      item.montantDepense / item.montantAlloue;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(
                        item.categorie,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Alloué: ${item.montantAlloue}€  Dépensé: ${item.montantDepense}€",
                          ),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.purple,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.purple),
                        onPressed: () {
                          // Ouvrir l'écran de modification pour ce budget
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
