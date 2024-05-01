import 'package:flutter/material.dart';
import 'package:electrifind/services/car_service.dart';


class AddCarDialog extends StatefulWidget {
  final VoidCallback updateData;

  const AddCarDialog({super.key, required this.updateData});

  @override
  AddCarDialogState createState() => AddCarDialogState();
}


class AddCarDialogState extends State<AddCarDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? selectedBrand;
  String? selectedModel;
  List<String> brandList = [];
  List<String> modelList = [];

  late String carBrand;
  late String carModel;
  late String carName;
  late String carDescription;


  @override
  void initState() {
    super.initState();
    _fetchBrands();
  }

  Future<void> _fetchBrands() async {
    try {
      List<String> brands = await CarService().getAllBrands();
      setState(() {
        brandList = brands;
        //selectedBrand = null;
      });
    } catch (e) {
      throw Exception('Error fetching brands: $e');
    }
  }

  Future<void> _fetchModels(String brand) async {
    try {
      setState(() {
        modelList.clear(); // Limpiar la lista de modelos antes de cargar los nuevos modelos
      });
      Set<String> models = await CarService().getBrandModels(brand);
      setState(() {
        modelList.addAll(models.toList()); // Agregar los nuevos modelos
      });
    } catch (e) {
      throw Exception('Error fetching models: $e');
    }
  }


  Future<void> _saveCar() async {
    try {
      carName = _nameController.text;
      carDescription = _descriptionController.text;

      if (carName.isNotEmpty &&
          carDescription.isNotEmpty &&
          selectedBrand != null &&
          selectedModel != null
      ) {
        carBrand = selectedBrand!; 
        carModel = selectedModel!;
        await CarService().saveCar(
          carBrand,
          carModel,
          carName,
          carDescription
        );
        if (mounted) {
          Navigator.of(context).pop();
          widget.updateData();
        }
      }

      else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error'),
              content: const Text('Si us plau, completa tots els camps'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error'),
              content: const Text(
                  'Hi ha hagut un error per afegir el cotxe.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
      throw Exception('Error adding car: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 60, 227, 170),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      minimumSize: const Size(80, 30),
      maximumSize: const Size(100, 30),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );
    
    return SingleChildScrollView(
      child: Dialog(
        backgroundColor: const Color.fromARGB(255, 32, 32, 32),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
              padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ompliu les dades del vehicle:',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Nom:',
                        hintText: 'Introdueix el nom',
                        labelStyle: TextStyle(color: Colors.white),
                        hintStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _descriptionController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Descripció:',
                        hintText: 'Introdueix la descripció',
                        labelStyle: TextStyle(color: Colors.white),
                        hintStyle: TextStyle(color: Colors.white70),
                      ),
                      maxLines: null,
                    ),
                    const SizedBox(height: 30),
                    Row( 
                      children: [
                        Expanded( 
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Marca:',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              DropdownButton<String>(
                                isExpanded: true,
                                dropdownColor: const Color.fromARGB(255, 32, 32, 32),
                                value: selectedBrand,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    selectedBrand = newValue;
                                    _fetchModels(newValue!);
                                    modelList = [];
                                    selectedModel = null;
                                  });
                                },
                                items: brandList.map<DropdownMenuItem<String>>((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(
                                      value,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20), 
                        Expanded( 
                          flex: 1,
                          child: Column( 
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Model:',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              DropdownButton<String>(
                                isExpanded: true,
                                dropdownColor: const Color.fromARGB(255, 32, 32, 32),
                                value: selectedModel,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    selectedModel = newValue;
                                  });
                                },
                                items: modelList.isNotEmpty
                                    ? modelList.map<DropdownMenuItem<String>>((String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                            value,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                        );
                                      }).toList()
                                    : [const DropdownMenuItem(value: null, child: Text(' '))],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Cancel·lar',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: _saveCar,
                      style: buttonStyle,
                      child: const Text(
                        'Afegir',
                        style: TextStyle(
                          color: Colors.black,
                        )
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
