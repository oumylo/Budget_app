import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../models/transaction_model.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<TransactionModel>> _transactionsFuture;
  String? _selectedType;
  final currencyFormatter = NumberFormat("#,##0", "fr_FR");

  double _totalRevenus = 0;
  double _totalDepenses = 0;
  double _budget = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    _transactionsFuture = fetchTransactions();
    final transactions = await _transactionsFuture;

    double revenus = 0;
    double depenses = 0;

    for (var t in transactions) {
      if (t.type.toLowerCase() == 'revenu') {
        revenus += t.montant;
      } else if (t.type.toLowerCase() == 'dépense') {
        depenses += t.montant;
      }
    }

    setState(() {
      _totalRevenus = revenus;
      _totalDepenses = depenses;
      _budget = revenus;
    });
  }

  Future<List<TransactionModel>> fetchTransactions() async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/transactions'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TransactionModel.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des transactions');
    }
  }

  Future<void> deleteTransaction(int id) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:8000/api/transactions/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la suppression');
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final url = Uri.parse(
      'http://10.0.2.2:8000/api/transactions/${transaction.id}',
    );
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'montant': transaction.montant,
        'type': transaction.type,
        'date': transaction.date,
        'categorie': transaction.categorie,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la mise à jour');
    }
  }

  Future<void> showEditDialog(TransactionModel transaction) async {
    final montantController = TextEditingController(
      text: transaction.montant.toString(),
    );
    final categorieController = TextEditingController(
      text: transaction.categorie,
    );
    String selectedType = transaction.type;
    DateTime selectedDate = DateTime.parse(transaction.date);

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Modifier la transaction'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: montantController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Montant'),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Veuillez entrer un montant';
                          if (double.tryParse(value) == null)
                            return 'Montant invalide';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: selectedType,
                        decoration: const InputDecoration(labelText: 'Type'),
                        items: const [
                          DropdownMenuItem(
                            value: 'revenu',
                            child: Text('Revenu'),
                          ),
                          DropdownMenuItem(
                            value: 'dépense',
                            child: Text('Dépense'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setStateDialog(() {
                              selectedType = val;
                            });
                          }
                        },
                      ),
                      TextFormField(
                        controller: categorieController,
                        decoration: const InputDecoration(
                          labelText: 'Catégorie',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Text('Date : '),
                          TextButton(
                            child: Text(
                              DateFormat('dd/MM/yyyy').format(selectedDate),
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setStateDialog(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final updatedTransaction = TransactionModel(
                        id: transaction.id,
                        montant: double.parse(montantController.text),
                        type: selectedType,
                        date: selectedDate.toIso8601String(),
                        categorie: categorieController.text,
                      );
                      try {
                        await updateTransaction(updatedTransaction);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaction modifiée')),
                        );
                        await _refreshData();
                      } catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                      }
                    }
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions par Catégorie'),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem("Budget", _budget, Colors.purple),
                    _buildSummaryItem("Revenus", _totalRevenus, Colors.green),
                    _buildSummaryItem("Dépenses", _totalDepenses, Colors.red),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilterChip(
                label: const Text('Tous'),
                selected: _selectedType == null,
                onSelected: (_) {
                  setState(() => _selectedType = null);
                },
              ),
              const SizedBox(width: 10),
              FilterChip(
                label: const Text('Revenus'),
                selected: _selectedType == 'revenu',
                onSelected: (_) {
                  setState(() => _selectedType = 'revenu');
                },
              ),
              const SizedBox(width: 10),
              FilterChip(
                label: const Text('Dépenses'),
                selected: _selectedType == 'dépense',
                onSelected: (_) {
                  setState(() => _selectedType = 'dépense');
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<TransactionModel>>(
              future: _transactionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Aucune transaction trouvée.'),
                  );
                }

                final transactions = snapshot.data!;
                final filtered =
                    _selectedType == null
                        ? transactions
                        : transactions
                            .where((t) => t.type == _selectedType)
                            .toList();

                final transactionsParCategorie = groupBy(
                  filtered,
                  (TransactionModel t) => t.categorie,
                );

                return ListView(
                  children:
                      transactionsParCategorie.entries.map((entry) {
                        final categorie = entry.key;
                        final transactions = entry.value;

                        final totalCategorie = transactions.fold<double>(
                          0,
                          (sum, t) => sum + t.montant,
                        );

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: ExpansionTile(
                            title: Text(
                              '$categorie  (${currencyFormatter.format(totalCategorie)} FCFA)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            children:
                                transactions.map((t) {
                                  final dateFormatee = DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(DateTime.parse(t.date));

                                  return ListTile(
                                    leading: CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          t.type == 'revenu'
                                              ? Colors.green.shade100
                                              : Colors.red.shade100,
                                      child: Icon(
                                        t.type == 'revenu'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: 22,
                                        color:
                                            t.type == 'revenu'
                                                ? Colors.green
                                                : Colors.red,
                                      ),
                                    ),
                                    title: Text(
                                      "${currencyFormatter.format(t.montant)} FCFA",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            t.type == 'revenu'
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                      ),
                                    ),
                                    subtitle: Text(dateFormatee),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Chip(
                                          label: Text(
                                            t.type,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor:
                                              t.type == 'revenu'
                                                  ? Colors.green
                                                  : Colors.red,
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () => showEditDialog(t),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.grey,
                                          ),
                                          onPressed: () async {
                                            final confirm = await showDialog<
                                              bool
                                            >(
                                              context: context,
                                              builder:
                                                  (ctx) => AlertDialog(
                                                    title: const Text(
                                                      'Confirmer la suppression',
                                                    ),
                                                    content: const Text(
                                                      'Voulez-vous vraiment supprimer cette transaction ?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.of(
                                                              ctx,
                                                            ).pop(false),
                                                        child: const Text(
                                                          'Annuler',
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.of(
                                                              ctx,
                                                            ).pop(true),
                                                        child: const Text(
                                                          'Supprimer',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );

                                            if (confirm == true) {
                                              try {
                                                await deleteTransaction(t.id);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Transaction supprimée',
                                                    ),
                                                  ),
                                                );
                                                await _refreshData();
                                              } catch (e) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text('Erreur: $e'),
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                          ),
                        );
                      }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          "${currencyFormatter.format(value)} FCFA",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
