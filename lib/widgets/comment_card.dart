import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CommentCard extends StatelessWidget {
  final dynamic snap;
  const CommentCard({super.key, required this.snap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundImage:
                snap.data()['usrPic'] == null || snap.data()['usrPic'] == ''
                    ? const AssetImage('assets/images/sampleprof.jpeg')
                    : NetworkImage(
                        snap.data()['usrPic'],
                      ),
            radius: 18,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat.yMMMd().format(
                        snap.data()['commentedOn'].toDate(),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                                text: snap.data()['usrName'],
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18
                                )),
                          ],
                        ),
                      ),
                      // SizedBox(
                      //   child: Row(
                      //     mainAxisAlignment: MainAxisAlignment.end,
                      //     children: [
                      //       IconButton(
                      //         onPressed: () {},
                      //         icon: snap.data()['likes'].contains(userId)?const Icon(
                      //         Icons.favorite,
                      //           size: 20,
                      //         ): const Icon(
                      //         Icons.favorite_border,
                      //           size: 20,
                      //         ),
                      //       ),
                      //       IconButton(
                      //         onPressed: () {},
                      //         icon: snap.data()['likes'].contains(userId)?const Icon(
                      //         Icons.favorite,
                      //           size: 20,
                      //         ): const Icon(
                      //         Icons.heart_broken_outlined,
                      //           size: 20,
                      //         ),
                      //       ),
                      //       IconButton(
                      //         onPressed: () {},
                      //         icon: const Icon(
                      //           Icons.report_rounded,
                      //           size: 20,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                            text: ' ${snap.data()['comment']}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
