import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'mystore',
      theme: ThemeData(primarySwatch: Colors.pink),
      home: ProductPage(),
    );
  }
}

class ProductPage extends StatefulWidget {
  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  List products = [];
  final String baseUrl = "https://fakestoreapi.com/products";

  Future<void> fetchProducts() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      setState(() {
        products = json.decode(response.body);
      });
    }
  }

  Future<void> saveProduct(
      {int? id,
      required String title,
      required double price,
      required String description,
      required String image,
      required String category}) async {
    final url = id == null ? baseUrl : "$baseUrl/$id";
    final response = await (id == null
        ? http.post(Uri.parse(url),
            headers: {"Content-Type": "application/json"},
            body: json.encode({
              "title": title,
              "price": price,
              "description": description,
              "image": image,
              "category": category
            }))
        : http.put(Uri.parse(url),
            headers: {"Content-Type": "application/json"},
            body: json.encode({
              "title": title,
              "price": price,
              "description": description,
              "image": image,
              "category": category
            })));

    if (response.statusCode == 200 || response.statusCode == 201) {
      fetchProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(id == null
              ? "✅ Product Created Successfully"
              : "✏️ Product Updated Successfully"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    if (response.statusCode == 200) {
      fetchProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("🗑️ Product Deleted Successfully"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  void openFormDialog({Map? product}) {
    final titleController =
        TextEditingController(text: product != null ? product['title'] : "");
    final priceController = TextEditingController(
        text: product != null ? product['price'].toString() : "");
    final descriptionController =
        TextEditingController(text: product != null ? product['description'] : "");
    final imageController =
        TextEditingController(text: product != null ? product['image'] : "https://i.pravatar.cc");
    final categoryController =
        TextEditingController(text: product != null ? product['category'] : "");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(product == null ? "Create Product" : "Update Product"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: InputDecoration(labelText: "Title")),
                TextField(controller: priceController, decoration: InputDecoration(labelText: "Price"), keyboardType: TextInputType.number),
                TextField(controller: descriptionController, decoration: InputDecoration(labelText: "Description")),
                TextField(controller: imageController, decoration: InputDecoration(labelText: "Image URL")),
                TextField(controller: categoryController, decoration: InputDecoration(labelText: "Category")),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text(product == null ? "Create" : "Update"),
              onPressed: () {
                Navigator.pop(context);
                saveProduct(
                  id: product != null ? product['id'] : null,
                  title: titleController.text,
                  price: double.tryParse(priceController.text) ?? 0,
                  description: descriptionController.text,
                  image: imageController.text,
                  category: categoryController.text,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FakeStore CRUD"),
        centerTitle: true,
      ),
      body: products.isEmpty
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          child: Image.network(
                            product['image'],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(Icons.broken_image, size: 50),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text("\$${product['price']}", style: TextStyle(color: Colors.pink)),
                          ],
                        ),
                      ),
                      ButtonBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => openFormDialog(product: product)),
                          IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteProduct(product['id'])),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openFormDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}