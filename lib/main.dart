// ignore_for_file: annotate_overrides, use_build_context_synchronously, deprecated_member_use, unused_local_variable, avoid_print, sort_child_properties_last, avoid_unnecessary_containers

import 'package:flutter/material.dart';
import 'package:smart_budet_tracker/nofication_service.dart';
import 'package:smart_budet_tracker/widget.dart';
import 'package:smart_budet_tracker/logic.dart';
import 'package:smart_budet_tracker/database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
 // await NotificationService.initNotifications();

  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BudgutTrackerScreen(),
    );
  }
}

class BudgutTrackerScreen extends StatefulWidget {
  const BudgutTrackerScreen({super.key});
  @override
  State<BudgutTrackerScreen> createState() => _MyBudgutTrackerState();
}

class _MyBudgutTrackerState extends State<BudgutTrackerScreen> {
  bool isEnglish = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    Map<String, double> data = await DatabaseHelper.instance.loadBudgetVariables();
    List<Map<String, dynamic>> savedTransactions = await DatabaseHelper.instance.getTransactions();

    setState(() {
      totalBudget = data['totalBudget'] ?? 0.0;
      spend = data['spend'] ?? 0.0;
      remaining = data['remaining'] ?? 0.0;
      myTransactions = savedTransactions;
    });
  }

  bool isWarningSeen = false;

  @override
  Widget build(BuildContext context) {
    bool isArabic = !isEnglish;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xff029197),
          centerTitle: true,
          title: Text(
            isArabic ? 'متابع الميزانية الذكي' : 'Smart Budget Tracker',
            style: const TextStyle(color: Colors.white, fontSize: 25),
          ),
          leading: IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: () {
              setState(() {
                isEnglish = !isEnglish;
              });
            },
          ),
          actions: [
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  color: Colors.white,
                  onPressed: () {
                    setState(() {
                      isWarningSeen = true;
                    });

                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Row(
                          children: [
                            Icon(
                              progress >= 0.8
                                  ? Icons.warning_amber_rounded
                                  : Icons.info_outline,
                              color: progress >= 0.8 ? Colors.red : Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              progress >= 0.8
                                  ? (isArabic ? 'تحذير الميزانية' : 'Budget Warning')
                                  : (isArabic ? 'متابع الميزانية الذكي' : 'Smart Budget Tracker'),
                              style: TextStyle(
                                color: progress >= 0.8
                                    ? Colors.red
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        content: Text(
                          progress >= 0.8
                              ? (isArabic
                                  ? 'لقد استهلكت ${(progress * 100).toStringAsFixed(0)}% من ميزانيتك\n\nالمتبقي: $remaining جنيه'
                                  : 'You have used ${(progress * 100).toStringAsFixed(0)}% of your budget\n\nRemaining: $remaining EGP')
                              : (isArabic
                                  ? 'المبلغ المستهلك ${(progress * 100).toStringAsFixed(0)}%\n\nالمتبقي: $remaining جنيه'
                                  : 'Amount spent ${(progress * 100).toStringAsFixed(0)}%\n\nRemaining: $remaining EGP'),
                          style: const TextStyle(fontSize: 16),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(isArabic ? 'حسناً' : 'OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                if (progress >= 0.8 && !isWarningSeen)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Column(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircleAvatar(
                                      backgroundColor: Color(0xffD8F3EE),
                                      child: Icon(Icons.account_balance_wallet),
                                    ),
                                  ),
                                  Text(isArabic ? 'المستهلك' : 'Spent'),
                                  Text(
                                    '$spend ${isArabic ? 'جنيه' : 'EGP'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 40),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  child: Text(isArabic ? 'إجمالي الميزانية' : 'Total Budget'),
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext dialogContext) {
                                        return StatefulBuilder(
                                          builder: (context, setDialogState) {
                                            bool isTextNotEmpty =
                                                budgetController.text
                                                    .trim()
                                                    .isNotEmpty;
                                            bool canReset = totalBudget > 0;

                                            return AlertDialog(
                                              title: Text(isArabic ? 'إجمالي الميزانية' : 'Total Budget'),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  TextField(
                                                    controller: budgetController,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    onChanged: (text) {
                                                      setDialogState(() {});
                                                    },
                                                    decoration: InputDecoration(
                                                      hintText: isArabic
                                                          ? 'أدخل المبلغ بالجنيه'
                                                          : 'Enter the Amount EGP',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    budgetController.clear();
                                                    Navigator.pop(dialogContext);
                                                  },
                                                  child: Text(
                                                    isArabic ? 'إلغاء' : 'Cancel',
                                                    style: const TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                                if (!isTextNotEmpty && canReset)
                                                  ElevatedButton(
                                                    onPressed: () async {
                                                      await DatabaseHelper
                                                          .instance
                                                          .deleteAllTransactions();
                                                      setState(() {
                                                        totalBudget = 0.0;
                                                        remaining = 0.0;
                                                        spend = 0.0;
                                                        myTransactions.clear();
                                                      });

                                                      await DatabaseHelper
                                                          .instance
                                                          .saveBudgetVariables(
                                                        totalBudget,
                                                        spend,
                                                        remaining,
                                                      );

                                                      budgetController.clear();
                                                      Navigator.pop(dialogContext);
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: Colors.red,
                                                    ),
                                                    child: Text(
                                                      isArabic ? 'إعادة ضبط' : 'Reset',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                if (isTextNotEmpty)
                                                  ElevatedButton(
                                                    onPressed: () async {
                                                      double? amount =
                                                          double.tryParse(
                                                        budgetController.text,
                                                      );
                                                      if (amount != null &&
                                                          amount >= 0) {
                                                        Map<String, dynamic> newRow =
                                                            {
                                                          'title': isArabic
                                                              ? 'تم إضافة مبلغ لإجمالي الميزانية'
                                                              : 'Added EGP to total budget',
                                                          'amount': amount,
                                                          'data': DateTime.now()
                                                              .toString()
                                                              .split(' ')[0],
                                                          'time': TimeOfDay.now()
                                                              .format(context)
                                                              .toString(),
                                                          'isIncome': true,
                                                        };

                                                        int newId =
                                                            await DatabaseHelper
                                                                .instance
                                                                .insertTransaction(
                                                                    newRow);
                                                        newRow['id'] = newId;

                                                        setState(() {
                                                          totalBudget += amount;
                                                          remaining += amount;
                                                          myTransactions.insert(
                                                              0, newRow);
                                                        });

                                                        await DatabaseHelper
                                                            .instance
                                                            .saveBudgetVariables(
                                                          totalBudget,
                                                          spend,
                                                          remaining,
                                                        );

                                                        NotificationService
                                                            .showTransactionNotification(
                                                          type: 'budget',
                                                          amount: amount,
                                                          remaining: remaining,
                                                        );

                                                        budgetController.clear();
                                                        Navigator.pop(dialogContext);
                                                      }
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: Colors.green,
                                                    ),
                                                    child: Text(
                                                      isArabic ? 'إضافة' : 'Add',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                                Text(
                                  '$totalBudget ${isArabic ? 'جنيه' : 'EGP'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 23),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(isArabic ? 'المتبقي:' : 'Remaining:'),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$remaining ${isArabic ? 'جنيه' : 'EGP'}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                backgroundColor: const Color(0xff29A88F),
                                minHeight: 12,
                                value: getBudgetProgress(),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.red,
                                ),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${(getBudgetProgress() * 100).toStringAsFixed(0)} %',
                              ),
                              Text(
                                '${((1 - getBudgetProgress()) * 100).toStringAsFixed(0)} %',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isArabic ? 'إضافة مصروف جديد' : 'Add New Expense', style: const TextStyle(fontSize: 20)),
                      MyWidget(
                        hintText: isArabic ? 'المصروف' : 'Expense',
                        icon: Icons.edit_note,
                        controller: budgetController,
                      ),
                      const SizedBox(height: 10),
                      MyWidget(
                        hintText: isArabic ? 'المبلغ (جنيه)' : 'Amount (EGP)',
                        icon: Icons.payments_outlined,
                        controller: expenseController,
                        keyboardType: TextInputType.number,
                        isNumericOnly: true,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        items: expenseCategories.keys.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Row(
                              children: [
                                Icon(
                                  expenseCategories[category],
                                  color: const Color(0xff29A88F),
                                ),
                                const SizedBox(width: 10),
                                Text(category),
                              ],
                            ),
                          );
                        }).toList(),
                        decoration: InputDecoration(
                          hintText: selectedCategory,
                          prefixIcon: const Icon(
                            Icons.category_outlined,
                            color: Color(0xff29A88F),
                          ),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        onChanged: (selecedValue) {
                          setState(() {
                            selectedCategory = selecedValue ?? (isArabic ? 'الفئة' : 'Category');
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (expenseController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isArabic ? 'برجاء إدخال مبلغ المصروف' : 'Please enter the expense amount',
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            double expenseAmount =
                                double.tryParse(expenseController.text) ?? 0.0;

                            if (expenseAmount <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isArabic ? 'برجاء إدخال مبلغ صحيح أكبر من الصفر' : 'Please enter a valid amount greater than zero',
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            bool isSuccess = processAndAddExpense();

                            if (isSuccess) {
                              Map<String, dynamic> newRow = {
                                'title': budgetController.text.trim().isNotEmpty
                                    ? budgetController.text.trim()
                                    : selectedCategory,
                                'amount': expenseAmount,
                                'data': DateTime.now().toString().split(' ')[0],
                                'time': TimeOfDay.now().format(context).toString(),
                                'isIncome': false,
                              };

                              int newId = await DatabaseHelper
                                  .instance
                                  .insertTransaction(newRow);
                              newRow['id'] = newId;

                              setState(() {});

                              NotificationService.showTransactionNotification(
                                type: 'expense',
                                amount: expenseAmount,
                                remaining: remaining,
                              );

                              await DatabaseHelper.instance.saveBudgetVariables(
                                totalBudget,
                                spend,
                                remaining,
                              );

                              expenseController.clear();
                              budgetController.clear();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isArabic ? 'عذراً، المبلغ المطلوب يتجاوز الميزانية المتبقية' : 'Sorry, the requested amount exceeds the remaining budget',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff29A88F),
                            foregroundColor: Colors.white,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add),
                              const SizedBox(width: 5),
                              Text(isArabic ? 'إضافة مصروف' : 'Add Expense'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(width: 2, color: const Color(0xffF1F1F1)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5.0, left: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(isArabic ? 'المصروفات الأخيرة' : 'Recent Expenses',
                              style: const TextStyle(fontSize: 18)),
                          Padding(
                            padding: const EdgeInsets.only(right: 20.0),
                            child: InkWell(
                              onTap: () {
                                if (myTransactions.isNotEmpty) {
                                  showAllTransactionsDialog(
                                    context,
                                    myTransactions: myTransactions,
                                    spend: spend,
                                    remaining: remaining,
                                    totalBudget: totalBudget,
                                    onUpdate:
                                        (double newSpend, double newRemaining) {
                                      setState(() {
                                        spend = newSpend;
                                        remaining = newRemaining;
                                      });
                                    },
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(isArabic ? 'لا توجد معاملات لعرضها' : 'No transactions to display'),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                isArabic ? 'عرض الكل' : 'View All',
                                style: const TextStyle(
                                  color: Color(0xFF29A88F),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    const Divider(height: 1, thickness: 0.8),
                    const SizedBox(height: 8.0),
                    myTransactions.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20.0),
                            child: Center(
                              child: Text(
                                isArabic ? 'لم يتم إضافة مصروفات بعد' : 'No expenses added yet',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: myTransactions.map((item) {
                              int index = myTransactions.indexOf(item);
                              bool isLast = index == myTransactions.length - 1;

                              return Column(
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor: const Color(0xFF29A88F)
                                          .withOpacity(0.1),
                                      child: Icon(
                                        item['icon'] ?? Icons.category,
                                        color: const Color(0xFF29A88F),
                                      ),
                                    ),
                                    title: Text(
                                      item['title'] ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      item['data'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          (item['isIncome'] ?? false) == true
                                              ? '+${item['amount']} ${isArabic ? 'جنيه' : 'EGP'}'
                                              : '-${item['amount']} ${isArabic ? 'جنيه' : 'EGP'}',
                                          style: TextStyle(
                                            color: (item['isIncome'] ?? false) ==
                                                    true
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_forever_rounded,
                                            color: Colors.grey,
                                            size: 28,
                                          ),
                                          onPressed: () async {
                                            if (myTransactions[index]['id'] !=
                                                null) {
                                              final int transactionId =
                                                  myTransactions[index]['id']
                                                      as int;
                                              await DatabaseHelper.instance
                                                  .deleteTransaction(
                                                      transactionId);
                                            }

                                            setState(() {
                                              myTransactions.removeAt(index);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    const Divider(height: 1, thickness: 0.5),
                                ],
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}