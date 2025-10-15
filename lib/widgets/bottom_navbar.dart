import 'package:flutter/material.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(
              Icons.home,
              color: widget.currentIndex == 0 ? Colors.blue : Colors.grey,
            ),
            onPressed: () => widget.onTap(0),
          ),
          IconButton(
            icon: Icon(
              Icons.account_balance_wallet,
              color: widget.currentIndex == 1 ? Colors.blue : Colors.grey,
            ),
            onPressed: () => widget.onTap(1),
          ),
          const SizedBox(width: 48), // space untuk tombol tengah (scan)
          IconButton(
            icon: Icon(
              Icons.history,
              color: widget.currentIndex == 2 ? Colors.blue : Colors.grey,
            ),
            onPressed: () => widget.onTap(2),
          ),
          IconButton(
            icon: Icon(
              Icons.person,
              color: widget.currentIndex == 3 ? Colors.blue : Colors.grey,
            ),
            onPressed: () => widget.onTap(3),
          ),
        ],
      ),
    );
  }
}
