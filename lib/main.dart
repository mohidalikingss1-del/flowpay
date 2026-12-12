import 'package:flutter/material.dart';

void main() {
  runApp(const FlowpayApp());
}

class FlowpayApp extends StatelessWidget {
  const FlowpayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flowpay Digital Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
        useMaterial3: true,
      ),
      home: const FlowpayHomeScreen(),
    );
  }
}

class FlowpayHomeScreen extends StatefulWidget {
  const FlowpayHomeScreen({super.key});

  @override
  State<FlowpayHomeScreen> createState() => _FlowpayHomeScreenState();
}

class _FlowpayHomeScreenState extends State<FlowpayHomeScreen> {
  static const String _securityPin = '1234';
  static const Map<String, double> _currencies = {
    'USD - US Dollar': 1.0,
    'PKR - Pakistani Rupee': 278.50,
    'EUR - Euro': 0.92,
    'GBP - British Pound': 0.79,
    'AED - UAE Dirham': 3.67,
    'SAR - Saudi Riyal': 3.75,
    'INR - Indian Rupee': 84.10,
    'CAD - Canadian Dollar': 1.38,
    'AUD - Australian Dollar': 1.52,
    'JPY - Japanese Yen': 153.20,
    'CNY - Chinese Yuan': 7.24,
    'TRY - Turkish Lira': 34.40,
  };

  double _balanceUsd = 5000;
  final Map<String, _Recipient> _recipients = {
    'ali@flowpay.com': _Recipient(
      name: 'Ali Khan (Pakistan)',
      balance: 12000,
      currency: 'PKR - Pakistani Rupee',
    ),
    'john@flowpay.com': _Recipient(
      name: 'John Doe (USA)',
      balance: 850,
      currency: 'USD - US Dollar',
    ),
    'sara@flowpay.com': _Recipient(
      name: 'Sara Ahmed (UAE)',
      balance: 3200,
      currency: 'AED - UAE Dirham',
    ),
  };
  final List<_WalletTransaction> _transactions = [];

  String _selectedSendCurrency = 'USD - US Dollar';
  String _selectedReceiveCurrency = 'PKR - Pakistani Rupee';

  final TextEditingController _receiverEmailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  @override
  void dispose() {
    _receiverEmailController.dispose();
    _amountController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _initiateTransfer() {
    final email = _receiverEmailController.text.trim().toLowerCase();
    final amount = double.tryParse(_amountController.text.trim());

    if (email.isEmpty || amount == null || !amount.isFinite || amount <= 0) {
      _showMessage(
        'Barah-e-karam sahi receiver email aur amount darj karein.',
        Colors.red,
      );
      return;
    }

    final recipient = _recipients[email];
    if (recipient == null) {
      _showMessage(
        'Yeh Flowpay account maujood nahi hai. Try: ali@flowpay.com',
        Colors.red,
      );
      return;
    }

    final sendCurrency = _selectedSendCurrency;
    final receiveCurrency = _selectedReceiveCurrency;
    final amountInUsd = amount / _currencies[sendCurrency]!;
    if (amountInUsd > _balanceUsd) {
      _showMessage('Aap ke wallet mein itna balance maujood nahi hai!', Colors.red);
      return;
    }

    final convertedAmount = amountInUsd * _currencies[receiveCurrency]!;
    _pinController.clear();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Safe Transfer Verification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Receiver: ${recipient.name}'),
            const SizedBox(height: 8),
            Text('You send: ${amount.toStringAsFixed(2)} ${_currencyCode(sendCurrency)}'),
            Text(
              'They receive: ${convertedAmount.toStringAsFixed(2)} ${_currencyCode(receiveCurrency)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinController,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: '4-digit demo PIN (1234)',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _pinController.clear();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (_pinController.text != _securityPin) {
                _pinController.clear();
                _showMessage('Ghalat PIN! Transfer rok di gayi hai.', Colors.red);
                return;
              }

              _pinController.clear();
              Navigator.pop(dialogContext);
              _completeTransfer(
                email: email,
                sentAmount: amount,
                amountInUsd: amountInUsd,
                receivedAmount: convertedAmount,
                sendCurrency: sendCurrency,
                receiveCurrency: receiveCurrency,
              );
            },
            child: const Text('Confirm & Send'),
          ),
        ],
      ),
    );
  }

  void _completeTransfer({
    required String email,
    required double sentAmount,
    required double amountInUsd,
    required double receivedAmount,
    required String sendCurrency,
    required String receiveCurrency,
  }) {
    final recipient = _recipients[email]!;
    final name = recipient.name;
    setState(() {
      _balanceUsd -= amountInUsd;
      recipient.balance =
          recipient.balance / _currencies[recipient.currency]! *
              _currencies[receiveCurrency]! +
          receivedAmount;
      recipient.currency = receiveCurrency;
      _transactions.insert(
        0,
        _WalletTransaction(
          recipient: name,
          sent: '${sentAmount.toStringAsFixed(2)} ${_currencyCode(sendCurrency)}',
          received:
              '${receivedAmount.toStringAsFixed(2)} ${_currencyCode(receiveCurrency)}',
        ),
      );
      _amountController.clear();
    });

    _showMessage(
      'Mubarak! ${receivedAmount.toStringAsFixed(2)} ${_currencyCode(receiveCurrency)} '
      'mehfooz tareeqay se $name ke account mein pohanch gaye hain.',
      Colors.green,
    );
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  String _currencyCode(String currency) => currency.split(' ').first;

  void _selectRecipient(String email) {
    final recipient = _recipients[email]!;
    setState(() {
      _receiverEmailController.text = email;
      _selectedReceiveCurrency = recipient.currency;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flowpay Wallet',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceCard(),
            const SizedBox(height: 24),
            const Text(
              'Send Money Globally',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildTransferForm(),
            const SizedBox(height: 24),
            _buildRecipients(),
            const SizedBox(height: 24),
            _buildTransactionHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.indigo, Colors.blueAccent],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Global Balance',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${_balanceUsd.toStringAsFixed(2)} USD',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '≈ ${(_balanceUsd * _currencies['PKR - Pakistani Rupee']!).toStringAsFixed(0)} PKR',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferForm() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _receiverEmailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (value) {
                final recipient = _recipients[value.trim().toLowerCase()];
                if (recipient != null) {
                  setState(() => _selectedReceiveCurrency = recipient.currency);
                }
              },
              decoration: const InputDecoration(
                labelText: 'Receiver Flowpay ID / Email',
                hintText: 'e.g. ali@flowpay.com',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _initiateTransfer(),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixIcon: Icon(Icons.payments_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            _buildCurrencyDropdown(
              label: 'Your Currency',
              value: _selectedSendCurrency,
              onChanged: (value) => setState(() => _selectedSendCurrency = value!),
            ),
            const SizedBox(height: 12),
            _buildCurrencyDropdown(
              label: 'Receiver Currency',
              value: _selectedReceiveCurrency,
              onChanged: (value) => setState(() => _selectedReceiveCurrency = value!),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _initiateTransfer,
                icon: const Icon(Icons.send),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Review Transfer'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyDropdown({
    required String label,
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: _currencies.keys
          .map((currency) => DropdownMenuItem<String>(
                value: currency,
                child: Text(currency, overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildRecipients() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Demo recipients',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._recipients.entries.map((entry) {
          final recipient = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.shade50,
                child: const Icon(Icons.person, color: Colors.indigo),
              ),
              title: Text(recipient.name),
              subtitle: Text(entry.key),
              trailing: Text(
                '${recipient.balance.toStringAsFixed(2)} ${_currencyCode(recipient.currency)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => _selectRecipient(entry.key),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTransactionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Transactions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_transactions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: Text('Your completed transfers will appear here.')),
            ),
          )
        else
          ..._transactions.map(
            (transaction) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.check, color: Colors.green),
                ),
                title: Text(transaction.recipient),
                subtitle: Text('Sent ${transaction.sent}\nReceived ${transaction.received}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
      ],
    );
  }
}

class _Recipient {
  _Recipient({required this.name, required this.balance, required this.currency});

  final String name;
  double balance;
  String currency;
}

class _WalletTransaction {
  const _WalletTransaction({
    required this.recipient,
    required this.sent,
    required this.received,
  });

  final String recipient;
  final String sent;
  final String received;
}
