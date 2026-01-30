import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart';

import '../../models/user.dart';
import '../../services/api_service.dart';

class UsersFormScreen extends StatefulWidget {
  final UsersModel? user;
  const UsersFormScreen({super.key, this.user});

  @override
  State<UsersFormScreen> createState() => _UsersFormScreenState();
}

class _UsersFormScreenState extends State<UsersFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  XFile? selectedXFile;
  File? selectedImage;
  String initialImageUrl = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.user != null) {
      nameController.text = widget.user!.name;
      emailController.text = widget.user!.email;
      passwordController.text = "";
      initialImageUrl = widget.user?.image ?? "";
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);

    if (xfile != null) {
      setState(() {
        selectedXFile = xfile;
        if (!kIsWeb) selectedImage = File(xfile.path);
      });
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final user = UsersModel(
      id: widget.user?.id,
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text.isEmpty
          ? null
          : passwordController.text,
      image: initialImageUrl,
    );

    bool success;

    if (widget.user == null) {
      success = await ApiService.uploadUser(user, selectedXFile);
    } else {
      success = await ApiService.updateUserWithImage(user, selectedXFile);
    }

    setState(() => isLoading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan user")));
    }
  }

  InputDecoration proInput(String label) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.blue, width: 1.2),
      ),
    );
  }

  Widget buildImagePreview() {
    if (!kIsWeb && selectedImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(selectedImage!, height: 180, fit: BoxFit.cover),
      );
    }

    if (kIsWeb && selectedXFile != null) {
      return FutureBuilder(
        future: selectedXFile!.readAsBytes(),
        builder: (c, snapshot) {
          if (snapshot.hasData) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                snapshot.data!,
                height: 180,
                fit: BoxFit.cover,
              ),
            );
          }
          return const SizedBox();
        },
      );
    }

    if (selectedXFile == null && initialImageUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          "http://localhost/pos_api/uploads_users/$initialImageUrl",
          height: 180,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Icon(Icons.person, size: 80, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: Text(
          widget.user == null ? "Tambah User" : "Edit User",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0.6,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: FadeInUp(
        duration: const Duration(milliseconds: 350),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // AVATAR
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: selectedImage != null
                              ? FileImage(selectedImage!)
                              : (kIsWeb && selectedXFile != null)
                              ? null
                              : (initialImageUrl.isNotEmpty)
                              ? NetworkImage(
                                  "http://localhost/pos_api/uploads_users/$initialImageUrl",
                                )
                              : null as ImageProvider?,
                          child:
                              (initialImageUrl.isEmpty &&
                                  selectedXFile == null &&
                                  selectedImage == null)
                              ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: pickImage,
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  TextFormField(
                    controller: nameController,
                    decoration: proInput("Nama User"),
                    validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: emailController,
                    decoration: proInput("Email"),
                    validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: passwordController,
                    decoration: proInput("Password"),
                    obscureText: true,
                    validator: (v) => widget.user == null && v!.isEmpty
                        ? "Wajib diisi"
                        : null,
                  ),
                  const SizedBox(height: 25),

                  buildImagePreview(),
                  const SizedBox(height: 25),

                  // BUTTON
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            )
                          : const Text(
                              "Simpan",
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:animate_do/animate_do.dart';

// import '../../models/user.dart';
// import '../../services/api_service.dart';

// class UsersFormScreen extends StatefulWidget {
//   final UsersModel? user;
//   const UsersFormScreen({super.key, this.user});

//   @override
//   State<UsersFormScreen> createState() => _UsersFormScreenState();
// }

// class _UsersFormScreenState extends State<UsersFormScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();

//   XFile? selectedXFile;
//   File? selectedImage;
//   String initialImageUrl = "";

//   @override
//   void initState() {
//     super.initState();

//     if (widget.user != null) {
//       nameController.text = widget.user!.name;
//       emailController.text = widget.user!.email;
//       passwordController.text = widget.user?.password ?? "";
//       initialImageUrl = widget.user?.image ?? "";
//     }
//   }

//   Future<void> pickImage() async {
//     final picker = ImagePicker();
//     final xfile = await picker.pickImage(source: ImageSource.gallery);

//     if (xfile != null) {
//       setState(() {
//         selectedXFile = xfile;
//         if (!kIsWeb) {
//           selectedImage = File(xfile.path);
//         }
//       });
//     }
//   }

//   Future<void> submit() async {
//     if (!_formKey.currentState!.validate()) return;

//     final user = UsersModel(
//       id: widget.user?.id,
//       name: nameController.text,
//       email: emailController.text,
//       password: passwordController.text.isEmpty
//           ? null
//           : passwordController.text,
//       image: initialImageUrl,
//     );

//     bool success;

//     if (widget.user == null) {
//       success = await ApiService.uploadUser(user, selectedXFile);
//     } else {
//       success = await ApiService.updateUserWithImage(user, selectedXFile);
//     }

//     if (success) {
//       Navigator.pop(context, true);
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan user")));
//     }
//   }

//   InputDecoration proInput(String label) {
//     return InputDecoration(
//       labelText: label,
//       floatingLabelBehavior: FloatingLabelBehavior.auto,
//       filled: true,
//       fillColor: Colors.grey.shade100,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide(color: Colors.grey.shade300),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide(color: Colors.grey.shade300),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: const BorderSide(color: Colors.blue, width: 1.2),
//       ),
//     );
//   }

//   Widget buildImagePreview() {
//     // Show selected file (mobile)
//     if (!kIsWeb && selectedImage != null) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(14),
//         child: Image.file(selectedImage!, height: 160, fit: BoxFit.cover),
//       );
//     }

//     // Show selected file (web)
//     if (kIsWeb && selectedXFile != null) {
//       return FutureBuilder(
//         future: selectedXFile!.readAsBytes(),
//         builder: (c, snapshot) {
//           if (snapshot.hasData) {
//             return ClipRRect(
//               borderRadius: BorderRadius.circular(14),
//               child: Image.memory(
//                 snapshot.data!,
//                 height: 160,
//                 fit: BoxFit.cover,
//               ),
//             );
//           }
//           return const SizedBox();
//         },
//       );
//     }

//     // Show old image if editing
//     if (selectedXFile == null && initialImageUrl.trim().isNotEmpty) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(14),
//         child: Image.network(
//           "http://localhost/pos_api/uploads_users/$initialImageUrl",
//           height: 160,
//           fit: BoxFit.cover,
//         ),
//       );
//     }

//     return const SizedBox();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F6F8),
//       appBar: AppBar(
//         title: Text(
//           widget.user == null ? "Tambah User" : "Edit User",
//           style: const TextStyle(fontWeight: FontWeight.bold),
//         ),
//         elevation: 0.6,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//       ),

//       body: FadeInUp(
//         duration: const Duration(milliseconds: 350),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Container(
//             padding: const EdgeInsets.all(22),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(18),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.04),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),

//             child: Form(
//               key: _formKey,
//               child: ListView(
//                 children: [
//                   // ===========================
//                   //   AVATAR PREVIEW
//                   // ===========================
//                   Center(
//                     child: Stack(
//                       alignment: Alignment.bottomRight,
//                       children: [
//                         CircleAvatar(
//                           radius: 55,
//                           backgroundColor: Colors.grey.shade300,
//                           backgroundImage: selectedImage != null
//                               ? FileImage(selectedImage!)
//                               : (selectedXFile != null && kIsWeb)
//                               ? null
//                               : (initialImageUrl.isNotEmpty)
//                               ? NetworkImage(
//                                   "http://localhost/pos_api/uploads_users/$initialImageUrl",
//                                 )
//                               : null as ImageProvider?,
//                           child:
//                               (initialImageUrl.isEmpty &&
//                                   selectedXFile == null &&
//                                   selectedImage == null)
//                               ? const Icon(
//                                   Icons.person,
//                                   size: 60,
//                                   color: Colors.white,
//                                 )
//                               : null,
//                         ),

//                         Positioned(
//                           bottom: 0,
//                           right: 0,
//                           child: InkWell(
//                             onTap: pickImage,
//                             child: Container(
//                               width: 38,
//                               height: 38,
//                               decoration: BoxDecoration(
//                                 color: Colors.blue,
//                                 shape: BoxShape.circle,
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.2),
//                                     blurRadius: 6,
//                                     offset: const Offset(0, 3),
//                                   ),
//                                 ],
//                               ),
//                               child: const Icon(
//                                 Icons.camera_alt,
//                                 size: 20,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 25),

//                   // ===========================
//                   //   INPUT FIELDS
//                   // ===========================
//                   TextFormField(
//                     controller: nameController,
//                     decoration: proInput("Nama User"),
//                     validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
//                   ),
//                   const SizedBox(height: 14),

//                   TextFormField(
//                     controller: emailController,
//                     decoration: proInput("Email"),
//                     validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
//                   ),
//                   const SizedBox(height: 14),

//                   TextFormField(
//                     controller: passwordController,
//                     decoration: proInput("Password"),
//                     obscureText: true,
//                     validator: (v) => widget.user == null && v!.isEmpty
//                         ? "Wajib diisi"
//                         : null,
//                   ),
//                   const SizedBox(height: 20),

//                   // ===========================
//                   // IMAGE PREVIEW
//                   // ===========================
//                   buildImagePreview(),
//                   const SizedBox(height: 25),

//                   // ===========================
//                   //   BUTTON
//                   // ===========================
//                   SizedBox(
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: submit,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         elevation: 2,
//                       ),
//                       child: const Text(
//                         "Simpan",
//                         style: TextStyle(fontSize: 17, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
