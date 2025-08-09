class Transaction {
  final String id;
  final String title;
  final String category;
  final double amount;
  final String type;
  final String date;
  final String notes;
  final String location;  // Add this
  final String method;    // Add this
  final String time;   // Add this

  Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.notes = '',
    this.location = '',
    this.method = '',
    this.time = '',
  });
}