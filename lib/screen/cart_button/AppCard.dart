import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String? unit;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor = Colors.cyanAccent,
    this.unit,
    this.onTap,
  });

  bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
          MediaQuery.of(context).size.width < 1100;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    final tablet = isTablet(context);

    // 🔥 scale theo màn hình
    final padding = mobile ? 14.0 : tablet ? 18.0 : 22.0;
    final iconSize = mobile ? 20.0 : tablet ? 24.0 : 28.0;
    final titleSize = mobile ? 12.0 : 13.5;
    final valueSize = mobile ? 18.0 : tablet ? 22.0 : 26.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: mobile ? 8 : 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(mobile ? 6 : 8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: iconSize),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: titleSize,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            SizedBox(height: mobile ? 12 : 18),

            /// 🔹 VALUE
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: valueSize,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (unit != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text(
                      unit!,
                      style: TextStyle(
                        color: iconColor.withOpacity(0.8),
                        fontSize: mobile ? 10 : 12,
                      ),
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