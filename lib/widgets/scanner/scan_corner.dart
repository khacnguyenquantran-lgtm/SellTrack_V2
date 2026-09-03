import 'package:flutter/material.dart';

class ScanFrame extends StatelessWidget {
  const ScanFrame({super.key});

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      width: 300,
      height: 130,

      child: Stack(

        children: [

          _corner(
            Alignment.topLeft,
          ),

          _corner(
            Alignment.topRight,
          ),

          _corner(
            Alignment.bottomLeft,
          ),

          _corner(
            Alignment.bottomRight,
          ),

        ],

      ),

    );

  }

  Widget _corner(Alignment alignment){

    return Align(

      alignment: alignment,

      child: Container(

        width: 34,

        height: 34,

        decoration: BoxDecoration(

          border: Border(

            top: alignment.y==-1
                ? const BorderSide(color: Colors.white,width:4)
                : BorderSide.none,

            bottom: alignment.y==1
                ? const BorderSide(color: Colors.white,width:4)
                : BorderSide.none,

            left: alignment.x==-1
                ? const BorderSide(color: Colors.white,width:4)
                : BorderSide.none,

            right: alignment.x==1
                ? const BorderSide(color: Colors.white,width:4)
                : BorderSide.none,

          ),

        ),

      ),

    );

  }

}