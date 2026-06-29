import 'package:flutter/material.dart';

import '../emergency/emergency_list_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatelessWidget {

  const DashboardScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(
        0xFFF8F8F8,
      ),

      appBar: AppBar(

        backgroundColor: Colors.white,

        elevation: 0,

        title: const Text(

          "MedAidConnect",

          style: TextStyle(

            color: Color(
              0xFFB8860B,
            ),

            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(

        child: Padding(

          padding: const EdgeInsets.all(
            16,
          ),

          child: Column(

            children: [

              Container(

                width: double.infinity,

                padding: const EdgeInsets.all(
                  20,
                ),

                decoration: BoxDecoration(

                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),

                  gradient:
                  const LinearGradient(

                    colors: [

                      Color(
                        0xFFD4AF37,
                      ),

                      Color(
                        0xFFFFD700,
                      ),
                    ],
                  ),
                ),

                child: const Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      "Welcome Back",

                      style: TextStyle(

                        color:
                        Colors.white,

                        fontSize: 18,
                      ),
                    ),

                    SizedBox(
                      height: 10,
                    ),

                    Text(

                      "Together We Save Lives",

                      style: TextStyle(

                        color:
                        Colors.white,

                        fontSize: 24,

                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    SizedBox(
                      height: 20,
                    ),

                    Text(

                      "₹25,00,000 Pooled Fund",

                      style: TextStyle(

                        color:
                        Colors.white,

                        fontSize: 22,

                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              Row(

                children: [

                  Expanded(

                    child: statCard(

                      "128",

                      "Lives Helped",

                      Icons.favorite,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(

                    child: statCard(

                      "14",

                      "Active Cases",

                      Icons.local_hospital,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 10,
              ),

              Row(

                children: [

                  Expanded(

                    child: statCard(

                      "₹5L",

                      "Your Donations",

                      Icons.volunteer_activism,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(

                    child: statCard(

                      "98%",

                      "Success Rate",

                      Icons.trending_up,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 25,
              ),

              const Align(

                alignment:
                Alignment.centerLeft,

                child: Text(

                  "Quick Actions",

                  style: TextStyle(

                    fontSize: 22,

                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(
                height: 15,
              ),

              actionCard(

                context,

                Icons.favorite,

                "Donate Now",

                const EmergencyListScreen(),
              ),

              actionCard(

                context,

                Icons.local_hospital,

                "Emergency Cases",

                const EmergencyListScreen(),
              ),

              actionCard(

                context,

                Icons.person,

                "My Profile",

                const ProfileScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statCard(
      String value,
      String title,
      IconData icon,
      ) {

    return Card(

      elevation: 4,

      shape: RoundedRectangleBorder(

        borderRadius:
        BorderRadius.circular(
          16,
        ),
      ),

      child: Padding(

        padding: const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            Icon(

              icon,

              color: const Color(
                0xFFD4AF37,
              ),

              size: 35,
            ),

            const SizedBox(
              height: 10,
            ),

            Text(

              value,

              style: const TextStyle(

                fontSize: 22,

                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            Text(

              title,

              textAlign:
              TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget actionCard(
      BuildContext context,
      IconData icon,
      String title,
      Widget screen,
      ) {

    return Card(

      elevation: 4,

      margin: const EdgeInsets.only(
        bottom: 12,
      ),

      shape: RoundedRectangleBorder(

        borderRadius:
        BorderRadius.circular(
          16,
        ),
      ),

      child: ListTile(

        leading: CircleAvatar(

          backgroundColor:
          const Color(
            0xFFD4AF37,
          ),

          child: Icon(

            icon,

            color:
            Colors.white,
          ),
        ),

        title: Text(

          title,

          style: const TextStyle(

            fontWeight:
            FontWeight.bold,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
        ),

        onTap: () {

          Navigator.push(

            context,

            MaterialPageRoute(

              builder: (_) => screen,
            ),
          );
        },
      ),
    );
  }
}
