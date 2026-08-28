import 'package:flutter/material.dart';

void main() => runApp(const CalorieTrackerApp());

class CalorieTrackerApp extends StatelessWidget {
  const CalorieTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Calories',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const CalorieHomePage(),
    );
  }
}

class FoodEntry {
  const FoodEntry({required this.name, required this.calories});
  final String name;
  final int calories;
}

class CalorieHomePage extends StatefulWidget {
  const CalorieHomePage({super.key});

  @override
  State<CalorieHomePage> createState() => _CalorieHomePageState();
}

class _CalorieHomePageState extends State<CalorieHomePage> {
  static const int dailyGoal = 2000;
  final List<FoodEntry> _entries = [];

  int get _totalCalories =>
      _entries.fold(0, (total, entry) => total + entry.calories);

  Future<void> _showAddFoodDialog() async {
    final entry = await showDialog<FoodEntry>(
      context: context,
      builder: (_) => const AddFoodDialog(),
    );

    if (entry != null && mounted) {
      setState(() => _entries.add(entry));
    }
  }

  void _removeFood(int index) {
    final removedEntry = _entries[index];
    setState(() => _entries.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedEntry.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _entries.insert(index, removedEntry)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = dailyGoal - _totalCalories;
    final progress = (_totalCalories / dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('My Daily Calories'), centerTitle: true),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddFoodDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '$_totalCalories / $dailyGoal calories',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        remaining >= 0
                            ? '$remaining calories remaining'
                            : '${remaining.abs()} calories over your goal',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Today's food",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _entries.isEmpty
                    ? const Center(
                        child: Text(
                          'No food added yet.\nTap “Add food” to get started.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        itemCount: _entries.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              child: Icon(Icons.restaurant),
                            ),
                            title: Text(entry.name),
                            subtitle: Text('${entry.calories} calories'),
                            trailing: IconButton(
                              tooltip: 'Remove ${entry.name}',
                              onPressed: () => _removeFood(index),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddFoodDialog extends StatefulWidget {
  const AddFoodDialog({super.key});

  @override
  State<AddFoodDialog> createState() => _AddFoodDialogState();
}

class _AddFoodDialogState extends State<AddFoodDialog> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final calories = int.tryParse(_caloriesController.text);
    if (name.isEmpty || calories == null || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a food name and valid calories.')),
      );
      return;
    }
    Navigator.pop(context, FoodEntry(name: name, calories: calories));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add food'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Food name',
              hintText: 'Example: Turkey sandwich',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _caloriesController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Calories',
              hintText: 'Example: 450',
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
