import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class Header extends StatelessWidget {
  const Header({super.key, required this.height, required this.width});
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1),
        ],
      ),
      child: Row(
        children: [
          Spacer(flex: 10),
          Expanded(
            flex: 30,
            child: Icon(
              Icons.menu_rounded,
              color: Colors.black.withValues(alpha: 0.7),
              size: 35,
            ),
          ),
          Spacer(flex: 10),
          Expanded(
            flex: 80,
            child: Text(
              'WhiteBoard',
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight(500),
              ),
            ),
          ),

          Spacer(flex: 745),
          Expanded(
            flex: 1,
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Spacer(flex: 9),
          Expanded(
            flex: 30,
            child: SvgPicture.asset(
              height: height * 0.04,
              'icons/share.svg',
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.8),
                BlendMode.srcIn,
              ),
            ),
          ),
          Spacer(flex: 5),
          Expanded(
            flex: 65,
            child: Container(
              height: height * 0.06,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 47, 107, 249),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Spacer(flex: 10),
                  Expanded(
                    flex: 25,
                    child: SvgPicture.asset(
                      height: height * 0.030,
                      'icons/save.svg',
                      colorFilter: ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  Spacer(flex: 8),
                  Expanded(
                    flex: 47,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight(500),
                      ),
                    ),
                  ),
                  Spacer(flex: 10),
                ],
              ),
            ),
          ),
          Spacer(flex: 15),
        ],
      ),
    );
  }
}
