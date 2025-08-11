import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  AddTransactionScreenState createState() => AddTransactionScreenState();
}

class AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'dépense';
  final TextEditingController _amountController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedCategory;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _otherCategoryController =
      TextEditingController();

  final List<String> _expenseCategories = [
    'Transport',
    'Loyer',
    'Nourriture',
    'Santé',
    'Autres',
  ];

  final List<String> _incomeCategories = [
    'Salaire',
    'Prime',
    'Cadeau',
    'Autres',
  ];

  double _budget = 0.0;
  double _spent = 0.0;
  double _income = 0.0;

  double get _remainingBudget => _budget - _spent;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _budget = prefs.getDouble('budget') ?? 0.0;
      _spent = prefs.getDouble('spent') ?? 0.0;
      _income = prefs.getDouble('income') ?? 0.0;
    });
  }

  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('budget', _budget);
    await prefs.setDouble('spent', _spent);
    await prefs.setDouble('income', _income);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _sendTransactionToAPI(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/transactions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction ajoutée avec succès')),
        );

        _formKey.currentState?.reset();
        _amountController.clear();
        _descriptionController.clear();
        _otherCategoryController.clear();
        _selectedCategory = null;
        _selectedDate = DateTime.now();
        setState(() {});
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: ${response.body}')));
      }
    } catch (e) {
      print('Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de se connecter au serveur')),
      );
    }
  }

  void _submitTransaction() {
    if (_formKey.currentState!.validate()) {
      final double amount = double.parse(_amountController.text);

      if (_selectedType == 'dépense' && amount > _remainingBudget) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text("Budget insuffisant"),
                content: const Text(
                  "Vous ne pouvez pas effectuer cette dépense.",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("Fermer"),
                  ),
                ],
              ),
        );
        return;
      }

      if (_selectedType == 'revenu') {
        _budget += amount;
        _income += amount;
      } else if (_selectedType == 'dépense') {
        _spent += amount;
      }

      _saveData();

      String? selectedCategory =
          (_selectedCategory == 'Autres')
              ? _otherCategoryController.text
              : _selectedCategory;

      final data = {
        'type': _selectedType,
        'montant': _amountController.text,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'categorie': selectedCategory,
        'description': _descriptionController.text,
      };

      _sendTransactionToAPI(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une transaction'),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Dépense'),
                    selected: _selectedType == 'dépense',
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = 'dépense';
                        _selectedCategory = null;
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Revenu'),
                    selected: _selectedType == 'revenu',
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = 'revenu';
                        _selectedCategory = null;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Montant',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez saisir un montant';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Montant invalide';
                  }
                  if (double.parse(value) <= 0) {
                    return 'Le montant doit être positif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Date : ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_selectedType == 'dépense' || _selectedType == 'revenu')
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedCategory,
                  items:
                      (_selectedType == 'dépense'
                              ? _expenseCategories
                              : _incomeCategories)
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      if (value != 'Autres') {
                        _otherCategoryController.clear();
                      }
                    });
                  },
                  validator:
                      (value) =>
                          value == null
                              ? 'Veuillez sélectionner une catégorie'
                              : null,
                ),

              if (_selectedCategory == 'Autres')
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextFormField(
                    controller: _otherCategoryController,
                    decoration: const InputDecoration(
                      labelText: 'Saisir la nouvelle catégorie',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (_selectedCategory == 'Autres' &&
                          (value == null || value.isEmpty)) {
                        return 'Veuillez renseigner la catégorie';
                      }
                      return null;
                    },
                  ),
                ),

              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Text(
                'Budget restant: \$${_remainingBudget.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  color: _remainingBudget < 0 ? Colors.red : Colors.green,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Valider',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
