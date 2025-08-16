import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vendor_store/controllers/category_controller.dart';
import 'package:vendor_store/controllers/product_controller.dart';
import 'package:vendor_store/controllers/subcategory_controller.dart';
import 'package:vendor_store/models/category.dart';
import 'package:vendor_store/models/subcategory.dart';
import 'package:vendor_store/provider/vendor_provider.dart';

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ProductController _productController = ProductController();
  late Future<List<Category>> futureCategories;
  Future<List<Subcategory>>? futureSubcategories;
  late String productName;
  late int productPrice;
  late int quantity;
  late String description;

  bool isLoading = false;

  //late String name;
  Category? selectedCategory;
  Subcategory? selectedSubcategory;
  @override
  void initState() {
    super.initState();
    futureCategories = CategoryController().loadCategories();
  }

  // Create an instance of imagePicker to handle image selection
  final ImagePicker picker = ImagePicker();

  // initialize  an empty list to store the selected image
  List<File> images = [];

  // Define an function to choose image from the gallery
  chooseImage() async {
    // use the picker to select an image from the gallery
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    // check if no image is selected
    if (pickedFile == null) {
      print("No image selected");
    } else {
      // if an image was picked , update the state/UI to add the image to the list
      setState(() {
        images.add(File(pickedFile.path));
      });
    }
  }

  getSubcategoryByCategory(value) {
    // fetch subcategories base on the selected category
    futureSubcategories = SubcategoryController().getSubCategoryByCategoryName(
      value.name,
    );
    // reset the selectedSubcategory
    selectedSubcategory = null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.builder(
              shrinkWrap: true,
              itemCount: images.length + 1,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                // if the index is 0, display an iconButton to add new image
                return index == 0
                    ? Center(
                        child: IconButton(
                          onPressed: () {
                            chooseImage();
                          },
                          icon: Icon(Icons.add),
                        ),
                      )
                    : SizedBox(
                        width: 50,
                        height: 40,
                        child: Image.file(images[index - 1]),
                      );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      onChanged: (value) {
                        productName = value;
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Enter Product Name';
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Product Name',
                        hintText: 'Enter Product Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        productPrice = int.parse(value);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Enter Product Price';
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Product Price',
                        hintText: 'Enter Product Price',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        quantity = int.parse(value);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Enter Product Quantity';
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Product Quantity',
                        hintText: 'Enter Product Quantity',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: FutureBuilder<List<Category>>(
                      future: futureCategories,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text('Error: ${snapshot.error}'),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Center(child: Text('No Categories'));
                        } else {
                          return DropdownButton<Category>(
                            value: selectedCategory,
                            hint: Text('Select Category'),
                            items: snapshot.data!.map((Category category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(category.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedCategory = value;
                              });

                              getSubcategoryByCategory(selectedCategory);
                            },
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: FutureBuilder<List<Subcategory>>(
                      future: futureSubcategories,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text('Error: ${snapshot.error}'),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Center(child: Text('No Subcategories'));
                        } else {
                          return DropdownButton<Subcategory>(
                            value: selectedSubcategory,
                            hint: Text('Select SubCategory'),
                            items: snapshot.data!.map((
                              Subcategory subcategory,
                            ) {
                              return DropdownMenuItem(
                                value: subcategory,
                                child: Text(subcategory.subCategoryName),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedSubcategory = value;
                              });

                              //getSubcategoryByCategory(selectedCategory);
                            },
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    child: TextFormField(
                      onChanged: (value) {
                        description = value;
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Enter Product Description';
                        } else {
                          return null;
                        }
                      },
                      maxLines: 3,
                      maxLength: 500,
                      decoration: InputDecoration(
                        labelText: 'Enter Product Description',
                        hintText: 'Enter Product Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(15.0),
              child: InkWell(
                onTap: () async {
                  if (_formKey.currentState!.validate() &&
                      selectedCategory != null &&
                      selectedSubcategory != null &&
                      images.isNotEmpty) {
                    setState(() {
                      isLoading = true;
                    });

                    final fullName = ref.read(vendorProvider)!.fullName;
                    final vendorId = ref.read(vendorProvider)!.id;

                    try {
                      await _productController.uploadProduct(
                        productName: productName,
                        productPrice: productPrice,
                        quantity: quantity,
                        description: description,
                        category: selectedCategory!.name,
                        vendorId: vendorId,
                        fullName: fullName,
                        subCategory: selectedSubcategory!.subCategoryName,
                        pickedImages: images,
                        context: context,
                      );

                      setState(() {
                        isLoading = false;
                        selectedCategory = null;
                        selectedSubcategory = null;
                        images.clear();
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Product uploaded successfully'),
                        ),
                      );
                    } catch (e) {
                      setState(() {
                        isLoading = false;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Upload failed: ${e.toString()}'),
                        ),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please fill all fields and add images'),
                      ),
                    );
                  }
                },
                child: Container(
                  height: 50,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade900,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: isLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Upload Product',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.7,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// -------------------------------------------------//


// This code write chatgpt.
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vendor_store/controllers/category_controller.dart';
// import 'package:vendor_store/controllers/product_controller.dart';
// import 'package:vendor_store/controllers/subcategory_controller.dart';
// import 'package:vendor_store/models/category.dart';
// import 'package:vendor_store/models/subcategory.dart';
// import 'package:vendor_store/provider/vendor_provider.dart';

// class UploadScreen extends ConsumerStatefulWidget {
//   const UploadScreen({super.key});

//   @override
//   _UploadScreenState createState() => _UploadScreenState();
// }

// class _UploadScreenState extends ConsumerState<UploadScreen> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final ProductController _productController = ProductController();
//   late Future<List<Category>> futureCategories;
//   Future<List<Subcategory>>? futureSubcategories;

//   // Use nullable types and initialize as null
//   late String productName;
//   late int productPrice;
//   late int quantity;
//   late String description;

//   bool isLoading = false;

//   Category? selectedCategory;
//   Subcategory? selectedSubcategory;

//   final ImagePicker picker = ImagePicker();
//   List<File> images = [];

//   @override
//   void initState() {
//     super.initState();
//     futureCategories = CategoryController().loadCategories();
//   }

//   chooseImage() async {
//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() {
//         images.add(File(pickedFile.path));
//       });
//     }
//   }

//   getSubcategoryByCategory(Category? value) {
//     if (value == null) return;
//     futureSubcategories = SubcategoryController().getSubCategoryByCategoryName(
//       value.name,
//     );
//     selectedSubcategory = null;
//     setState(() {}); // Refresh subcategory dropdown
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Form(
//       key: _formKey,
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             GridView.builder(
//               shrinkWrap: true,
//               itemCount: images.length + 1,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: 4,
//                 mainAxisSpacing: 4,
//               ),
//               itemBuilder: (context, index) {
//                 return index == 0
//                     ? Center(
//                         child: IconButton(
//                           onPressed: chooseImage,
//                           icon: const Icon(Icons.add),
//                         ),
//                       )
//                     : SizedBox(
//                         width: 50,
//                         height: 40,
//                         child: Image.file(images[index - 1]),
//                       );
//               },
//             ),
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(
//                     width: 200,
//                     child: TextFormField(
//                       onChanged: (value) => productName = value,
//                       validator: (value) => value == null || value.isEmpty
//                           ? 'Enter Product Name'
//                           : null,
//                       decoration: const InputDecoration(
//                         labelText: 'Enter Product Name',
//                         hintText: 'Enter Product Name',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     width: 200,
//                     child: TextFormField(
//                       keyboardType: TextInputType.number,
//                       onChanged: (value) {
//                         productPrice = int.tryParse(value)!;
//                       },
//                       validator: (value) => value == null || value.isEmpty
//                           ? 'Enter Product Price'
//                           : null,
//                       decoration: const InputDecoration(
//                         labelText: 'Enter Product Price',
//                         hintText: 'Enter Product Price',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     width: 200,
//                     child: TextFormField(
//                       keyboardType: TextInputType.number,
//                       onChanged: (value) {
//                         quantity = int.tryParse(value)!;
//                       },
//                       validator: (value) => value == null || value.isEmpty
//                           ? 'Enter Product Quantity'
//                           : null,
//                       decoration: const InputDecoration(
//                         labelText: 'Enter Product Quantity',
//                         hintText: 'Enter Product Quantity',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     width: 200,
//                     child: FutureBuilder<List<Category>>(
//                       future: futureCategories,
//                       builder: (context, snapshot) {
//                         if (snapshot.connectionState ==
//                             ConnectionState.waiting) {
//                           return const Center(
//                             child: CircularProgressIndicator(),
//                           );
//                         } else if (snapshot.hasError) {
//                           return Center(
//                             child: Text('Error: ${snapshot.error}'),
//                           );
//                         } else if (!snapshot.hasData ||
//                             snapshot.data!.isEmpty) {
//                           return const Center(child: Text('No Categories'));
//                         } else {
//                           return DropdownButton<Category>(
//                             value: selectedCategory,
//                             hint: const Text('Select Category'),
//                             items: snapshot.data!.map((Category category) {
//                               return DropdownMenuItem(
//                                 value: category,
//                                 child: Text(category.name),
//                               );
//                             }).toList(),
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedCategory = value;
//                               });
//                               getSubcategoryByCategory(value);
//                             },
//                           );
//                         }
//                       },
//                     ),
//                   ),
//                   SizedBox(
//                     width: 200,
//                     child: FutureBuilder<List<Subcategory>>(
//                       future: futureSubcategories,
//                       builder: (context, snapshot) {
//                         if (snapshot.connectionState ==
//                             ConnectionState.waiting) {
//                           return const Center(
//                             child: CircularProgressIndicator(),
//                           );
//                         } else if (snapshot.hasError) {
//                           return Center(
//                             child: Text('Error: ${snapshot.error}'),
//                           );
//                         } else if (!snapshot.hasData ||
//                             snapshot.data!.isEmpty) {
//                           return const Center(child: Text('No Subcategories'));
//                         } else {
//                           return DropdownButton<Subcategory>(
//                             value: selectedSubcategory,
//                             hint: const Text('Select SubCategory'),
//                             items: snapshot.data!.map((
//                               Subcategory subcategory,
//                             ) {
//                               return DropdownMenuItem(
//                                 value: subcategory,
//                                 child: Text(subcategory.subCategoryName),
//                               );
//                             }).toList(),
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedSubcategory = value;
//                               });
//                             },
//                           );
//                         }
//                       },
//                     ),
//                   ),
//                   SizedBox(
//                     width: 400,
//                     child: TextFormField(
//                       onChanged: (value) => description = value,
//                       validator: (value) => value == null || value.isEmpty
//                           ? 'Enter Product Description'
//                           : null,
//                       maxLines: 3,
//                       maxLength: 500,
//                       decoration: const InputDecoration(
//                         labelText: 'Enter Product Description',
//                         hintText: 'Enter Product Description',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(15.0),
//               child: InkWell(
//                 onTap: () async {
//                   setState(() {
//                     isLoading = true;
//                   });

//                   final fullName = ref.read(vendorProvider)!.fullName;
//                   final vendorId = ref.read(vendorProvider)!.id;

//                   await _productController.uploadProduct(
//                     productName: productName,
//                     productPrice: productPrice,
//                     quantity: quantity,
//                     description: description,
//                     category: selectedCategory!.name,
//                     vendorId: vendorId,
//                     fullName: fullName,
//                     subCategory: selectedSubcategory!.subCategoryName,
//                     pickedImages: images,
//                     context: context,
//                   );

//                   setState(() {
//                     isLoading = false;
//                     selectedCategory = null;
//                     selectedSubcategory = null;
//                     images.clear();
//                   });
//                 },
//                 child: Container(
//                   height: 50,
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                     color: Colors.blue.shade900,
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Center(
//                     child: isLoading
//                         ? const CircularProgressIndicator(color: Colors.white)
//                         : const Text(
//                             'Upload Product',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 17,
//                               fontWeight: FontWeight.bold,
//                               letterSpacing: 1.7,
//                             ),
//                           ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
