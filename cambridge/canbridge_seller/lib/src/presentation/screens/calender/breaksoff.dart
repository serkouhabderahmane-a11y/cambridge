import 'package:canbridge_seller_clean/src/presentation/screens/calender/NewBreak.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BreaksDaysOffPage extends StatelessWidget {
  const BreaksDaysOffPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Breaks-Days off',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => NewBreakPage(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.blue, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Add new',
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.add, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DataTable(
              columnSpacing: 10,
              dividerThickness: 0,
              showBottomBorder: true,
              columns: const [
                DataColumn(
                    label: Text('Start date',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
                DataColumn(
                    label: Text('End date',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
                DataColumn(
                    label: Text('Start time',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
                DataColumn(
                    label: Text('End time',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
                DataColumn(
                    label: Text('',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
              ],
              rows: List.generate(2, (index) {
                return DataRow(
                  cells: [
                    DataCell(SizedBox(
                      width: 70,
                      child: Text(
                        '14/12/2024',
                        style: TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )),
                    DataCell(SizedBox(
                      width: 70,
                      child: Text(
                        '14/12/2024',
                        style: TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )),
                    DataCell(SizedBox(
                      width: 50,
                      child: Text(
                        '16:15',
                        style: TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )),
                    DataCell(SizedBox(
                      width: 50,
                      child: Text(
                        '17:15',
                        style: TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )),
                    DataCell(
                      SizedBox(
                          width: 20,
                          child: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                // Handle Edit
                              } else if (value == 'delete') {
                                // Handle Delete
                              }
                            },
                            itemBuilder: (BuildContext context) =>
                                <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'edit',
                                child: Text('Edit',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const PopupMenuItem<String>(
                                value: 'delete',
                                child: Text('Delete',
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                            icon: const Icon(Icons.more_vert, size: 18),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            offset: const Offset(
                                0, 30), // Adjust position if needed
                          )),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
