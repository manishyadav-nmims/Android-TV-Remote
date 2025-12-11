import 'package:flutter/material.dart';

class DPadWidget extends StatelessWidget {
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onCenter;

  const DPadWidget({
    Key? key,
    required this.onUp,
    required this.onDown,
    required this.onLeft,
    required this.onRight,
    required this.onCenter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 70,
            child: _buildButton(
              icon: Icons.keyboard_arrow_up,
              onPressed: onUp,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 70,
            child: _buildButton(
              icon: Icons.keyboard_arrow_down,
              onPressed: onDown,
            ),
          ),
          Positioned(
            left: 0,
            top: 70,
            child: _buildButton(
              icon: Icons.keyboard_arrow_left,
              onPressed: onLeft,
            ),
          ),
          Positioned(
            right: 0,
            top: 70,
            child: _buildButton(
              icon: Icons.keyboard_arrow_right,
              onPressed: onRight,
            ),
          ),
          Center(
            child: _buildCenterButton(onCenter),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({required IconData icon, required VoidCallback onPressed}) {
    return Material(
      color: Colors.grey[800],
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[700]!, width: 2),
          ),
          child: Icon(icon, color: Colors.white, size: 36),
        ),
      ),
    );
  }

  Widget _buildCenterButton(VoidCallback onPressed) {
    return Material(
      color: Colors.blue[700],
      borderRadius: BorderRadius.circular(35),
      elevation: 4,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: Colors.blue[900]!, width: 2),
          ),
          child: const Center(
            child: Text(
              'OK',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
