import 'package:flutter/material.dart';

class PriceCalculatorWidget extends StatelessWidget {
  final String pricePerKm; // The price per km as a string

  // Constructor to accept the price per km
  const PriceCalculatorWidget({super.key, required this.pricePerKm});

  @override
  Widget build(BuildContext context) {
    // Parse the price per km string into a double
    double pricePerKmDouble = double.tryParse(pricePerKm) ?? 0;

    // Calculate the cost for a 100 km round trip (100 km go + 100 km back)
    double totalCost = pricePerKmDouble * 200;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Colors.black),
              children: [
                const TextSpan(text: "Price per km: "),
                TextSpan(
                  text: "\$${pricePerKmDouble.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: Colors.black),
              children: [
                const TextSpan(
                    text:
                        "Total cost for a 100 km (go) + 100 km (back) trip: "),
                TextSpan(
                  text: "\$${totalCost.toStringAsFixed(0)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
