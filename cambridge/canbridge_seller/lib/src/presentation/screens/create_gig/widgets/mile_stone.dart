import 'package:flutter/material.dart';

import '../../../../core/color_constants.dart';
import '../../../widgets/card.dart';
import '../../../widgets/text_field.dart';

class MileStoneWidget extends StatelessWidget {
  MileStoneWidget({
    super.key,
    required this.titleController,
    required this.descriptionController,
    required this.onEditTap,
    required this.onDeleteTap, // Callback for deleting the milestone
  });

  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap; // Callback for deleting

  @override
  Widget build(BuildContext context) {
    return titleController.text.isNotEmpty
        ? Container(
            padding: const EdgeInsets.all(8.0),
            margin: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border:
                  Border.all(color: ColorConstants().primaryColor, width: 1),
              borderRadius: BorderRadius.circular(12),
              color: ColorConstants().thirdColor,
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.title,
                            color: ColorConstants().primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            titleController.text.isNotEmpty
                                ? titleController.text
                                : "No Title",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.description,
                            color: ColorConstants().primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              descriptionController.text.isNotEmpty
                                  ? descriptionController.text
                                  : "No Description",
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: ColorConstants().primaryColor,
                            ),
                            onPressed: onEditTap,
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: onDeleteTap, // Delete function
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        : SizedBox();
  }
}
