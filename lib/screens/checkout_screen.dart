// lib/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/utils/helpers.dart'; 
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// Impor CartItem dan globalCartItems untuk simulasi data
import 'package:digisphere_app/screens/cart_screen.dart'; 

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = 'credit-card'; // Default payment method

  // Ambil total dari globalCartItems untuk simulasi
  double get _checkoutTotal {
    return globalCartItems.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  void _processPayment() {
    // Simulasi proses pembayaran
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment Successful! Thank you for your order.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
    // Kosongkan keranjang (simulasi)
    globalCartItems.clear(); 
    // Kembali ke halaman utama (atau halaman sukses order)
    Navigator.of(context).popUntil((route) => route.isFirst); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    // Menampilkan item dari keranjang (simulasi)
                    if (globalCartItems.isNotEmpty)
                      ...globalCartItems.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('${item.product.name} (x${item.quantity})', style: const TextStyle(color: AppColors.secondaryText), overflow: TextOverflow.ellipsis,)),
                            Text(formatIDR(item.product.price * item.quantity), style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                      )).toList()
                    else
                      const Text('No items in cart to checkout.', style: TextStyle(color: AppColors.secondaryText)),
                    
                    const Divider(height: 24, thickness: 0.5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total to Pay', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(formatIDR(_checkoutTotal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.priceRed)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Payment Method Section
            Text('Payment Method', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _buildPaymentMethodTile(
              context: context,
              title: 'Credit Card',
              icon: FontAwesomeIcons.solidCreditCard, // Menggunakan solid icon
              value: 'credit-card',
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            _buildPaymentMethodTile(
              context: context,
              title: 'Bank Transfer',
              icon: FontAwesomeIcons.buildingColumns, // Icon bank
              value: 'bank-transfer',
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            _buildPaymentMethodTile(
              context: context,
              title: 'E-Wallet (Simulated)',
              icon: FontAwesomeIcons.wallet,
              value: 'e-wallet',
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            const SizedBox(height: 32),

            // Pay Now Button
            ElevatedButton(
              onPressed: _checkoutTotal > 0 ? _processPayment : null, // Disable jika total 0
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Pay Now'),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Your purchase will be available immediately after payment.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final bool isSelected = groupValue == value;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.accent : Colors.grey.shade300,
          width: isSelected ? 1.8 : 1,
        ),
      ),
      color: isSelected ? AppColors.accent.withOpacity(0.05) : AppColors.cardBackground,
      child: RadioListTile<String>(
        title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: AppColors.primaryText)),
        secondary: Icon(icon, color: isSelected ? AppColors.accent : AppColors.iconGrey, size: 20),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: AppColors.accent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        controlAffinity: ListTileControlAffinity.trailing, // Radio button di kanan
      ),
    );
  }
}