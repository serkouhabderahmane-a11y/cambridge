import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/controllers/location_controller.dart';
import 'package:get_it/get_it.dart';
import '/src/presentation/screens/proof_for_milestone/widgets/proof.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class ProofForMilestoneScreen extends StatefulWidget {
  const ProofForMilestoneScreen({
    super.key,
    required this.subServices,
    required this.orderId,
  });

  final SubServices subServices;
  final String orderId;

  static const routeName = "/Proof-Screen";

  @override
  State<ProofForMilestoneScreen> createState() =>
      _ProofForMilestoneScreenState();
}

class _ProofForMilestoneScreenState extends State<ProofForMilestoneScreen> {
  late double latitude;
  late double longitude;
  late String locationName;
  final LocationController _locationController = GetIt.I<LocationController>();
  int _currentStepIndex = 0;

  @override
  void initState() {
    super.initState();
    latitude = 0.0;
    longitude = 0.0;
    locationName = "";
    getLocation();
  }

  Future<void> getLocation() async {
    try {
      final locationData =
          await _locationController.handleGettingLocationDetails();
      setState(() {
        latitude = locationData['latitude'];
        longitude = locationData['longitude'];
        locationName = locationData['name'];
      });
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: SafeArea(
        child: CoverWidget(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(constants.responsivePadding20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  SizedBox(height: 10),
                  Text(
                    widget.subServices.title ?? "",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: constants.responsiveFontSize18,
                    ),
                  ),
                  SizedBox(height: 10),
                  _buildMilestoneStepper(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorConstants().secondaryColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back,
              color: ColorConstants().screenColor,
            ),
          ),
        ),
        HeadingWidget(
          title: 'Proofs For Milestone',
          color: ColorConstants().secondaryColor,
        ),
        const SizedBox(),
      ],
    );
  }

  Widget _buildMilestoneStepper() {
    return Stepper(
      physics: ClampingScrollPhysics(),
      currentStep: _currentStepIndex,
      controlsBuilder: (context, details) => const SizedBox(),
      onStepTapped: (index) {
        //  if (index <= _getCurrentStepIndex()) {
        setState(() {
          _currentStepIndex = index; // Update current step when tapped
        });
        //  }
      },
      steps: widget.subServices.milestones?.map((milestone) {
            bool isAchieved =
                milestone.status == "completed"; // Check if step is completed

            return Step(
              title: Text(
                milestone.title ?? "Milestone",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ColorConstants().primaryColor, // Red text for achieved
                ),
              ),
              subtitle: milestone.status == "approved"
                  ? Text("Proof added", style: TextStyle(color: Colors.green))
                  : Text("No proof yet", style: TextStyle(color: Colors.red)),
              content: ProofWidget(
                approuve: () async {
                  // Approve the milestone and update the status
                  await _approveMilestone(milestone);
                },
                location: true,
                orderId: widget.orderId,
                milestone: milestone.id?.toString() ?? '0',
                txt: widget.subServices.id?.toString() ?? '0',
                latitude: latitude,
                longitude: longitude,
                locationName: locationName,
                proof: milestone.proof,
              ),
              isActive: _currentStepIndex >=
                  (widget.subServices.milestones?.indexOf(milestone) ?? 0),
              state: _getStepState(milestone.status),
            );
          }).toList() ??
          [],
    );
  }

  Future<void> _approveMilestone(Milestones milestone) async {
    // This function will change the status of the milestone to "approved" and trigger the next step
    setState(() {
      milestone.status = "approved"; // Update the milestone status to approved
    });

    // Optionally, perform additional operations like calling an API to update the backend
    // For example, make an API call to update the milestone status in the database

    // Move to the next step
    setState(() {
      _currentStepIndex = _getCurrentStepIndex();
    });
    /*if (currentStepIndex < widget.subServices.milestones!.length - 1) {
      setState(() {
        // Proceed to the next step and update the step index
        _currentStepIndex = currentStepIndex + 1;
      });
    }*/
  }

  int _getCurrentStepIndex() {
    // Find the first milestone that is not completed or approved
    int index = widget.subServices.milestones?.indexWhere(
          (milestone) =>
              milestone.status != "completed" && milestone.status != "approved",
        ) ??
        0;
    return index == -1
        ? (widget.subServices.milestones?.length ?? 0) - 1
        : index;
  }

  StepState _getStepState(String? status) {
    if (status == "approved") return StepState.complete;
    if (status == "completed") return StepState.indexed;
    return StepState.disabled;
  }
}
