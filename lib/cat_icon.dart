import 'package:flutter/material.dart';
import 'models.dart';

// Real, colourful pictures (emoji) for every category, section and vehicle.
const Map<String, String> categoryEmoji = {
  // home
  'milk': '🥛', 'vegetables': '🥬', 'fruits': '🍎', 'grocery': '🛒', 'ration': '🌾', 'bakery': '🍞', 'kitchen': '🍳',
  'rent': '🏠', 'water': '💧', 'electricity': '💡', 'gas': '🔥', 'internet': '🌐', 'dth': '📺', 'recharge': '📱',
  'maintenance': '🛠️', 'cleaning': '🧹', 'maid': '👩‍🍳', 'medicines': '💊', 'medicine': '💊', 'hospital': '🏥',
  'education': '🎓', 'school': '🎒', 'gifts': '🎁', 'gift': '🎁', 'festival': '🪔', 'pets': '🐶', 'emi': '💳',
  'furniture': '🛋️', 'appliances': '🔌', 'decor': '🖼️', 'garden': '🪴', 'travel': '✈️', 'insurance': '🛡️',
  // personal
  'clothes': '👕', 'shoes': '👟', 'mobile': '📱', 'laptop': '💻', 'electronics': '🔌', 'gym': '🏋️', 'salon': '💇',
  'food': '🍔', 'restaurant': '🍽️', 'entertainment': '🎬', 'shopping': '🛍️', 'movies': '🎬', 'subscriptions': '📺',
  'books': '📚', 'hobbies': '🎨', 'health': '🩺', 'donation': '🙏', 'charity': '🙏', 'tax': '🧾', 'loan': '🏦',
  'fees': '🧾', 'personalcare': '🧴', 'accessories': '🕶️', 'sports': '⚽', 'trip': '🧳', 'hotel': '🏨',
  // vehicle
  'petrol': '⛽', 'diesel': '⛽', 'cng': '⛽', 'service': '🔧', 'repair': '🛠️', 'washing': '🧽', 'pollution': '🌫️',
  'challan': '🚓', 'tyres': '🛞', 'parking': '🅿️', 'toll': '🛣️', 'battery': '🔋', 'puc': '🌫️',
  // income
  'salary': '💼', 'business': '🏪', 'freelance': '🧑‍💻', 'interest': '📈', 'investment': '📊', 'milksales': '🥛',
  // savings
  'cash': '💵', 'bank': '🏦', 'fd': '🏛️', 'rd': '📆', 'sip': '🔁', 'mutualfund': '📊', 'gold': '🥇', 'silver': '🥈',
  'stocks': '📈', 'emergency': '🚨', 'goal': '🎯', 'others': '✨',
};

const Map<String, String> sectionEmoji = {
  'home': '🏠',
  'personal': '🧑',
  'vehicle': '🚗',
  'income': '💰',
  'savings': '🏦',
};

String vehicleEmoji(String? type) => type == 'car' ? '🚗' : '🏍️';

// Shows the emoji of a category, or the plain icon when there is no emoji for it.
class CatIcon extends StatelessWidget {
  final Category cat;
  final double size;
  final Color? color;

  const CatIcon({super.key, required this.cat, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    final e = categoryEmoji[cat.key];
    if (e == null) return Icon(cat.icon, size: size, color: color ?? Theme.of(context).colorScheme.primary);
    return SizedBox(
      width: size + 6,
      height: size + 6,
      child: Center(child: Text(e, style: TextStyle(fontSize: size * 0.92, height: 1.1))),
    );
  }
}

class EmojiBadge extends StatelessWidget {
  final String emoji;
  final double size;
  const EmojiBadge(this.emoji, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size + 6, height: size + 6, child: Center(child: Text(emoji, style: TextStyle(fontSize: size * 0.92, height: 1.1))));
  }
}
