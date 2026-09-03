/*
==========================================
SellTrack V1
File : deployment_screen.dart
Version : 2.8 (Base64 Image Support - No Storage Needed)
Status : READY
Author : OpenAI + Quân
==========================================
*/

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class DeploymentScreen extends StatefulWidget {
  const DeploymentScreen({super.key});

  @override
  State<DeploymentScreen> createState() => _DeploymentScreenState();
}

class _DeploymentScreenState extends State<DeploymentScreen> {
  String? selectedDeployment;

  final TextEditingController messageController =
      TextEditingController();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final ImagePicker _picker = ImagePicker();

  Uint8List? selectedImage;
  String? selectedImageName;

  bool isDeploying = false;
  String deploymentStep = '';

  // ============================================================
  // Dispose
  // ============================================================

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  // ============================================================
  // Select Deployment
  // ============================================================

  Future<void> selectDeployment() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select Deployment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.view_quilt_outlined,
                ),
                title: const Text('Planogram'),
                onTap: () {
                  Navigator.pop(
                    context,
                    'Planogram',
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.menu_book_outlined,
                ),
                title: const Text('Product Knowledge'),
                onTap: () {
                  Navigator.pop(
                    context,
                    'Product Knowledge',
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.new_releases_outlined,
                ),
                title: const Text('New Product'),
                onTap: () {
                  Navigator.pop(
                    context,
                    'New Product',
                  );
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (result == null) return;

    setState(() {
      selectedDeployment = result;
    });
  }

  // ============================================================
  // Pick Image
  // ============================================================

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,   // Giới hạn kích thước để chuỗi Base64 gọn nhẹ nhất có thể
        maxHeight: 800,
        imageQuality: 50, // Nén nhẹ chất lượng để tối ưu dung lượng lưu trữ Firestore
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      setState(() {
        selectedImage = bytes;
        selectedImageName = image.name;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot select image:\n$e',
          ),
        ),
      );
    }
  }

  // ============================================================
  // Remove Image
  // ============================================================

  void removeImage() {
    setState(() {
      selectedImage = null;
      selectedImageName = null;
    });
  }

  // ============================================================
  // Deploy (Base64 Method)
  // ============================================================

  Future<void> deploy() async {
    if (selectedDeployment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a deployment type.')),
      );
      return;
    }

    final message = messageController.text.trim();
    
    if (message.isEmpty && selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a message or select an image.')),
      );
      return;
    }

    setState(() {
      isDeploying = true;
      deploymentStep = 'Preparing...';
    });

    String currentStep = 'Preparing deployment';
    String? base64ImageString;

    try {
      // STEP 1 — CONVERT IMAGE TO BASE64 (Nếu có chọn ảnh)
      if (selectedImage != null) {
        currentStep = 'Processing image data';
        if (mounted) setState(() => deploymentStep = 'Processing image...');

        // Mã hóa mảng bytes thành chuỗi Base64
        base64ImageString = base64Encode(selectedImage!);
      }

      // STEP 2 — FIND ACTIVE PG
      currentStep = 'Finding active PG users';
      if (mounted) setState(() => deploymentStep = 'Finding active PG...');

      final pgSnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'PG')
          .get()
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw TimeoutException('Firestore PG query timeout'),
          );

      final targetUsers = pgSnapshot.docs
          .where((doc) => doc.data()['active'] == true)
          .map((doc) => doc.id)
          .where((id) => id.isNotEmpty)
          .toList();

      if (targetUsers.isEmpty) {
        throw Exception('No active PG users found.');
      }

      // STEP 3 — CREATE NOTIFICATION WITH BASE64
      currentStep = 'Creating notification';
      if (mounted) setState(() => deploymentStep = 'Sending notification...');

      await _firestore.collection('notifications').add({
        'title': selectedDeployment!,
        'type': 'Deployment',
        'message': message,
        'fileUrl': base64ImageString, // Lưu chuỗi Base64 vào đây (thay vì Storage URL)
        'fileType': base64ImageString != null ? 'image_base64' : null,
        'createdAt': FieldValue.serverTimestamp(),
        'targetUsers': targetUsers,
        'readBy': <String>[],
      }).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException('Firestore notification write timeout'),
      );

      if (!mounted) return;

      final deployedType = selectedDeployment!;
      final pgCount = targetUsers.length;

      setState(() {
        selectedDeployment = null;
        messageController.clear();
        selectedImage = null;
        selectedImageName = null;
        deploymentStep = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            'Deployment sent successfully (Base64 Mode).\n'
            'Type: $deployedType\n'
            'PG: $pgCount',
          ),
        ),
      );
    } on TimeoutException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(
            'Deployment timeout.\n'
            'Step: ${e.message?.isNotEmpty == true ? e.message : currentStep}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(
            'Deployment failed.\n'
            'Step: $currentStep\n'
            'Error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeploying = false;
          deploymentStep = '';
        });
      }
    }
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Deployment',
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [
            const SizedBox(height: 20),

            // --------------------------------------------------
            // Header
            // --------------------------------------------------

            const Icon(
              Icons.campaign_outlined,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            const Text(
              'Select Deployment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------
            // Deployment Type
            // --------------------------------------------------

            Card(
              elevation: 2,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(14),
              ),

              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                leading:
                    const CircleAvatar(
                  backgroundColor:
                      Color(0xffE3F2FD),

                  child: Icon(
                    Icons.category_outlined,
                    color: Colors.blue,
                  ),
                ),

                title: Text(
                  selectedDeployment ??
                      'Select Deployment',

                  style: TextStyle(
                    fontWeight:
                        selectedDeployment !=
                                null
                            ? FontWeight.bold
                            : FontWeight.normal,
                  ),
                ),

                trailing:
                    const Icon(
                  Icons
                      .keyboard_arrow_down_rounded,
                ),

                onTap: isDeploying
                    ? null
                    : selectDeployment,
              ),
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------
            // Message
            // --------------------------------------------------

            const Text(
              'Message (Optional if image selected)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller:
                  messageController,

              enabled: !isDeploying,

              maxLines: 5,
              minLines: 4,

              decoration:
                  InputDecoration(
                hintText:
                    'Enter deployment content...',

                alignLabelWithHint: true,

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14),
                ),

                enabledBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14),

                  borderSide:
                      BorderSide(
                    color:
                        Colors.grey.shade300,
                  ),
                ),

                focusedBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14),

                  borderSide:
                      const BorderSide(
                    color: Colors.blue,
                    width: 2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------
            // Image
            // --------------------------------------------------

            const Text(
              'Deployment Image (Optional if message entered)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            if (selectedImage == null)

              OutlinedButton.icon(
                onPressed:
                    isDeploying
                        ? null
                        : pickImage,

                icon:
                    const Icon(
                  Icons
                      .photo_library_outlined,
                ),

                label:
                    const Text(
                  'Select Image',
                ),

                style:
                    OutlinedButton.styleFrom(
                  minimumSize:
                      const Size(
                    double.infinity,
                    52,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                ),
              )

            else

              Card(
                clipBehavior:
                    Clip.antiAlias,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),

                child:
                    Column(
                      children: [
                        Image.memory(
                          selectedImage!,
                          width:
                              double.infinity,
                          fit:
                              BoxFit.contain,
                        ),

                        Padding(
                          padding:
                              const EdgeInsets.all(
                            10,
                          ),

                          child:
                              Row(
                            children: [
                              const Icon(
                                Icons
                                    .image_outlined,
                                color:
                                    Colors.blue,
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              Expanded(
                                child:
                                    Text(
                                  selectedImageName ??
                                      'Selected image',

                                  overflow:
                                      TextOverflow
                                          .ellipsis,
                                ),
                              ),

                              IconButton(
                                onPressed:
                                    isDeploying
                                        ? null
                                        : removeImage,

                                icon:
                                    const Icon(
                                  Icons
                                      .delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
              ),

            const SizedBox(height: 24),

            // --------------------------------------------------
            // Deploy Button
            // --------------------------------------------------

            SizedBox(
              height: 52,

              child:
                  ElevatedButton.icon(
                onPressed:
                    isDeploying
                        ? null
                        : deploy,

                icon:
                    isDeploying
                        ? const SizedBox(
                            width: 20,
                            height: 20,

                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )

                        : const Icon(
                            Icons
                                .campaign_outlined,
                          ),

                label:
                    Text(
                  isDeploying
                      ? (deploymentStep.isEmpty ? 'Deploying...' : deploymentStep)
                      : 'Deploy',
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Deployment to all active PG',
              textAlign:
                  TextAlign.center,

              style:
                  TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}