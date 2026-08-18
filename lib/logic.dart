// ignore_for_file: unused_element, unnecessary_null_comparison, unused_local_variable, avoid_print

import 'package:flutter/material.dart';
import 'package:smart_budet_tracker/database.dart';
import 'package:smart_budet_tracker/nofication_service.dart';

double progress = 0.0;
List<Map<String, dynamic>> myTransactions = [];
final Map<String, IconData> expenseCategories = const {
  'Food & Drinks': Icons.restaurant,
  'Transportation': Icons.directions_bus,
  'Shopping & Clothes': Icons.shopping_bag,
  'Entertainment': Icons.movie,
  'Bills & Utilities': Icons.receipt_long,
  'Health & Medical': Icons.medical_services,
  'Education & Courses': Icons.school,
  'Groceries': Icons.local_grocery_store,
  'Housing & Rent': Icons.home,
  'Maintenance & Repairs': Icons.build,
  'Sports & Fitness': Icons.fitness_center,
  'Subscriptions': Icons.subscriptions,
  'Gifts & Donations': Icons.card_giftcard,
  'Personal Care': Icons.face,
  'Travel & Trips': Icons.flight,
  'Business & Work': Icons.work,
  'Debts & Loans': Icons.account_balance_wallet,
  'Pets Care': Icons.pets,
  'Family & Kids': Icons.family_restroom,
  'Other': Icons.category,
};

final TextEditingController budgetController = TextEditingController();
final TextEditingController expenseController = TextEditingController();

String selectedCategory = 'Food & Drinks';
double spend = 0.0;
double remaining = 0.0;
double totalBudget = 0.0;
String title = '0';
double amount = 0.0;

class TransactionCard extends StatelessWidget {
  final String title;
  final double amount;
  final String data;
  final IconData icon;
  final bool isExpense;
  final VoidCallback onDelete;
  const TransactionCard({
    super.key,
    required this.title,
    required this.amount,
    required this.data,
    required this.icon,
    required this.isExpense,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirm Delete'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            );
          },
        );
      },

      key: Key(title),
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        onDelete();
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),

        child: Card(
          child: ListTile(
            leading: CircleAvatar(child: Icon(icon)),
            title: Text(title),
            subtitle: Text(data),
            trailing: Text(
              '$amount EGP',
              style: TextStyle(
                fontSize: 14,
                color: isExpense ? Colors.green : Colors.red,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String get formattedBudget => '$totalBudget EGP';

Widget viewAll() {
  return TransactionCard(
    title: title,
    amount: amount,
    data: '',
    icon: Icons.abc_rounded,
    isExpense: true,
    onDelete: () {
      print(' Deleted');
    },
  );
}

void setTotalBudget(double newBudget) {
  if (newBudget > 0) {
    totalBudget = newBudget;
    remaining = totalBudget - spend;
  }
}

bool processAndAddExpense() {
  double? amount = double.tryParse(expenseController.text);
  if (amount != null && amount > 0) {
    remaining = totalBudget - spend;
    if (remaining >= amount) {
      spend += amount;
      remaining = totalBudget - spend;

      final now = DateTime.now();
      final String formattedTime =
          "${now.hour > 12 ? now.hour - 12 : now.hour}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";

      myTransactions.insert(0, {
        'title': selectedCategory,
        'amount': amount,
        'data': DateTime.now().toString().split(' ')[0],
        'time': formattedTime,
        'icon': expenseCategories[selectedCategory] ?? Icons.category,
        'isIncome': false,
      });
      expenseController.clear();
      budgetController.clear();
      return true;
    }
  }
  expenseController.clear();
  budgetController.clear();
  return false;
}

double getBudgetProgress() {
  if (totalBudget <= 0.0) return 0.0;

  double progress = spend / totalBudget;
  if (progress > 1.0) return 1.0;
  if (progress < 0.0) return 0.0;
  if (progress >= 0.8) {
    NotificationService.showTransactionNotification(
      type: 'warning',
      amount: spend,
      remaining: remaining,
    );
  }
  return progress;
}

Color getProgressColor(double progress) {
  if (progress >= 0.9) {
    return Colors.red;
  } else if (progress >= 0.9) {
    return Colors.orange;
  } else {
    return const Color(0xff29A88F);
  }
}

void showAllTransactionsDialog(
  BuildContext context, {
  required List<Map<String, dynamic>> myTransactions,
  required double spend,
  required double remaining,
  required double totalBudget,
  required Function(double newSpend, double newRemaining) onUpdate,
  // required Function() saveTransactions,
}) {
  List<int> selectedIndices = [];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext ctx) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          bool isAllSelected =
              selectedIndices.length == myTransactions.length &&
              myTransactions.isNotEmpty;

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: Icon(
                        isAllSelected
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: const Color(0xFF29A88F),
                      ),
                      label: Text(
                        isAllSelected ? 'Deselect All' : 'Select All',
                        style: const TextStyle(color: Color(0xFF29A88F)),
                      ),
                      onPressed: () {
                        setModalState(() {
                          if (isAllSelected) {
                            selectedIndices.clear();
                          } else {
                            selectedIndices = List.generate(
                              myTransactions.length,
                              (index) => index,
                            );
                          }
                        });
                      },
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                      label: Text('Delete(${selectedIndices.length})'),
                      onPressed: selectedIndices.isEmpty
                          ? null
                          : () {
                              double removedAmount = 0.0;
                              selectedIndices.sort((a, b) => b.compareTo(a));

                              for (int index in selectedIndices) {
                                myTransactions.removeAt(index);
                              }

                              double updatedSpend = spend - removedAmount;
                              double updatedRemaining =
                                  totalBudget - updatedSpend;

                              onUpdate(updatedSpend, updatedRemaining);
                              //  saveTransactions();

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Selected transactions deleted successfully',
                                  ),
                                ),
                              );
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: myTransactions.isEmpty
                      ? const Center(child: Text('No transactions found'))
                      : ListView.builder(
                          itemCount: myTransactions.length,
                          itemBuilder: (context, index) {
                            final item = myTransactions[index];
                            final isSelected = selectedIndices.contains(index);

                            final bool isIncome =
                                item['isIncome'] == true ||
                                item['type'] == 'income' ||
                                (item['title'] != null &&
                                    (item['title'].toString().contains(
                                          'Added',
                                        ) ||
                                        item['title'].toString().contains(
                                          'budget',
                                        ) ||
                                        item['title'].toString().contains(
                                          'Total Budget',
                                        )));
                            return CheckboxListTile(
                              activeColor: const Color(0xFF29A88F),
                              value: isSelected,
                              onChanged: (bool? value) async {
                                if (myTransactions[index]['id'] != null) {
                                  final int transactionId =
                                      myTransactions[index]['id'] as int;
                                  await DatabaseHelper.instance
                                      .deleteTransaction(transactionId);
                                }

                                setModalState(() {
                                  if (value == true) {
                                    selectedIndices.add(index);
                                  } else {
                                    selectedIndices.remove(index);
                                  }
                                });
                              },
                              title: Text(
                                item['title'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isIncome
                                      ? Colors.green
                                      : Colors.black87,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '${item['data'] ?? ''}  •  ${item['time'] ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              secondary: isIncome
                                  ? Text(
                                      '+${item['amount']} EGP',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    )
                                  : Text(
                                      '-${item['amount']} EGP',
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
