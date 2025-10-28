import 'package:flutter/material.dart';
import '../../models/receipt.dart';
import '../../models/user_split.dart';
import '../../utils/bill_splitter.dart';
import '../../config/app_theme.dart';

class BillSplitScreen extends StatefulWidget {
  final Receipt receipt;

  const BillSplitScreen({
    Key? key,
    required this.receipt,
  }) : super(key: key);

  @override
  State<BillSplitScreen> createState() => _BillSplitScreenState();
}

class _BillSplitScreenState extends State<BillSplitScreen> {
  SplitMethod _selectedMethod = SplitMethod.equal;
  final List<SplitPerson> _people = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _tipController = TextEditingController();
  List<UserSplit> _userSplits = [];

  @override
  void initState() {
    super.initState();
    _addDefaultPerson();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  void _addDefaultPerson() {
    _people.add(SplitPerson(id: '1', name: 'Person 1'));
    _calculateSplit();
  }

  void _addPerson() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Person'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter person name',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.trim().isNotEmpty) {
                setState(() {
                  _people.add(SplitPerson(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameController.text.trim(),
                  ));
                  _nameController.clear();
                  _calculateSplit();
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removePerson(String id) {
    setState(() {
      _people.removeWhere((person) => person.id == id);
      _calculateSplit();
    });
  }

  void _calculateSplit() {
    final userMap = Map.fromEntries(
      _people.map((person) => MapEntry(person.id, person.name)),
    );

    final tipAmount = double.tryParse(_tipController.text) ?? 0.0;

    switch (_selectedMethod) {
      case SplitMethod.equal:
        _userSplits = BillSplitter.splitEqually(
          receipt: widget.receipt,
          userMap: userMap,
          tipAmount: tipAmount,
        );
        break;
      case SplitMethod.byItem:
        // TODO: Implement item assignment UI
        _userSplits = BillSplitter.splitByItemAssignment(
          receipt: widget.receipt,
          userMap: userMap,
          tipAmount: tipAmount,
        );
        break;
      case SplitMethod.custom:
        // TODO: Implement custom percentage UI
        _userSplits = BillSplitter.splitEqually(
          receipt: widget.receipt,
          userMap: userMap,
          tipAmount: tipAmount,
        );
        break;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Bill'),
      ),
      body: SingleChildScrollView(
        padding: AppTheme.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Amount Card
            Card(
              child: Padding(
                padding: AppTheme.cardPadding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${widget.receipt.currency} ${widget.receipt.totalAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Split Method Selection
            Text(
              'Split Method',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spacingS),
            SegmentedButton<SplitMethod>(
              segments: const [
                ButtonSegment(
                  value: SplitMethod.equal,
                  label: Text('Equal'),
                  icon: Icon(Icons.people),
                ),
                ButtonSegment(
                  value: SplitMethod.byItem,
                  label: Text('By Item'),
                  icon: Icon(Icons.shopping_cart),
                ),
                ButtonSegment(
                  value: SplitMethod.custom,
                  label: Text('Custom'),
                  icon: Icon(Icons.tune),
                ),
              ],
              selected: {_selectedMethod},
              onSelectionChanged: (Set<SplitMethod> newSelection) {
                setState(() {
                  _selectedMethod = newSelection.first;
                  _calculateSplit();
                });
              },
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Tip Input
            TextField(
              controller: _tipController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Tip Amount',
                prefixText: '${widget.receipt.currency} ',
              ),
              onChanged: (_) => _calculateSplit(),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // People List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'People (${_people.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addPerson,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Person'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),

            // Split Results
            if (_userSplits.isNotEmpty)
              ..._userSplits.map((split) => Card(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          split.userName[0].toUpperCase(),
                        ),
                      ),
                      title: Text(split.userName),
                      subtitle: Text(
                        'Subtotal: ${widget.receipt.currency} ${split.subtotal.toStringAsFixed(2)}\n'
                        'Tax: ${widget.receipt.currency} ${split.tax.toStringAsFixed(2)}\n'
                        'Tip: ${widget.receipt.currency} ${split.tip.toStringAsFixed(2)}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${widget.receipt.currency} ${split.total.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  )),
            const SizedBox(height: AppTheme.spacingXL),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // TODO: Save split
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Share split with people
                    },
                    child: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum SplitMethod { equal, byItem, custom }

class SplitPerson {
  final String id;
  final String name;

  SplitPerson({required this.id, required this.name});
}
