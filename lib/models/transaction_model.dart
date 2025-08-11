class TransactionModel {
  final int id; 
  final double montant;
  final String type;
  final String date;
  final String categorie;
  final String? description;

  TransactionModel({
    required this.id,
    required this.montant,
    required this.type,
    required this.date,
    required this.categorie,
    this.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      montant: double.parse(json['montant'].toString()),
      type: json['type'],
      date: json['date'],
      categorie:
          json['categorie'] is Map
              ? json['categorie']['nom'] ?? 'Inconnue'
              : json['categorie'].toString(),
    );
  }
}
