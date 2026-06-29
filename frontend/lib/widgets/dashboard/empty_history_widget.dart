import 'package:flutter/material.dart';

class EmptyHistoryWidget extends StatelessWidget {
  const EmptyHistoryWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.symmetric(
        vertical: 40,
      ),

      child: Column(

        children: [

          Container(

            width: 120,

            height: 120,

            decoration: BoxDecoration(

              color: const Color(
                0xFFD4AF37,
              ).withValues(alpha: .08),

              shape: BoxShape.circle,

            ),

            child: const Icon(

              Icons.favorite_border,

              size: 60,

              color: Color(0xFFD4AF37),

            ),

          ),

          const SizedBox(height: 24),

          const Text(

            "No Donations Yet",

            style: TextStyle(

              fontSize: 24,

              fontWeight: FontWeight.bold,

            ),

          ),

          const SizedBox(height: 12),

          Text(

            "Your donation history will appear here.\nStart helping patients today.",

            textAlign: TextAlign.center,

            style: TextStyle(

              color: Colors.grey.shade600,

              height: 1.6,

            ),

          ),

          const SizedBox(height: 30),

          ElevatedButton.icon(

            style: ElevatedButton.styleFrom(

              backgroundColor:
              const Color(0xFFD4AF37),

              foregroundColor: Colors.white,

              padding: const EdgeInsets.symmetric(

                horizontal: 30,

                vertical: 15,

              ),

              shape: RoundedRectangleBorder(

                borderRadius:
                BorderRadius.circular(30),

              ),

            ),

            icon: const Icon(Icons.favorite),

            label: const Text("Donate Now"),

            onPressed: () {

              Navigator.pop(context);

            },

          ),

        ],

      ),

    );
  }
}
