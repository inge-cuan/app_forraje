import 'package:flutter/material.dart';
import '../models/forraje_model.dart';
import '../services/database_service.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  late DatabaseService _dbService;
  final _formKey = GlobalKey<FormState>();

  String? _tipoForraje;
  late TextEditingController _numeroMuestreoController;
  late TextEditingController _pesoConstanteController;
  late TextEditingController _verdeController;
  late TextEditingController _smsController;
  late TextEditingController _constanteController;
  late TextEditingController _observacionesController;

  final List<String> _tiposForraje = [
    'Alfalfa',
    'Pasto Azul',
    'Trébol',
    'Avena',
    'Sorgo',
    'Maíz Forrajero',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    _dbService = DatabaseService();
    _numeroMuestreoController = TextEditingController();
    _pesoConstanteController = TextEditingController();
    _verdeController = TextEditingController();
    _smsController = TextEditingController();
    _constanteController = TextEditingController();
    _observacionesController = TextEditingController();
  }

  @override
  void dispose() {
    _numeroMuestreoController.dispose();
    _pesoConstanteController.dispose();
    _verdeController.dispose();
    _smsController.dispose();
    _constanteController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (_formKey.currentState!.validate() && _tipoForraje != null) {
      final forraje = Forraje(
        tipoForraje: _tipoForraje!,
        numeroMuestreo: int.parse(_numeroMuestreoController.text),
        pesoConstanteBolsa: double.parse(_pesoConstanteController.text),
        muestraForrajeVerde: double.parse(_verdeController.text),
        muestraForrajeSMS: double.parse(_smsController.text),
        muestraForrajeConstante: double.parse(_constanteController.text),
        observaciones: _observacionesController.text.isEmpty
            ? null
            : _observacionesController.text,
        fechaRegistro: DateTime.now(),
      );

      try {
        await _dbService.insertForraje(forraje);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registro guardado exitosamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Registro de Forraje'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Tipo de Forraje
              DropdownButtonFormField<String>(
                initialValue: _tipoForraje,
                hint: const Text('Selecciona tipo de forraje'),
                decoration: InputDecoration(
                  labelText: 'Tipo de Forraje',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.grass),
                ),
                items: _tiposForraje.map((tipo) {
                  return DropdownMenuItem(value: tipo, child: Text(tipo));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _tipoForraje = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona un tipo de forraje';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Número de Muestreo
              TextFormField(
                controller: _numeroMuestreoController,
                decoration: InputDecoration(
                  labelText: 'Número de Muestreo',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Peso Constante Bolsa
              TextFormField(
                controller: _pesoConstanteController,
                decoration: InputDecoration(
                  labelText: 'Peso Constante Bolsa (kg/gr)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Muestra Forraje Verde
              TextFormField(
                controller: _verdeController,
                decoration: InputDecoration(
                  labelText: 'Muestra Forraje Verde (kg/gr)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.eco),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Muestra Forraje SMS
              TextFormField(
                controller: _smsController,
                decoration: InputDecoration(
                  labelText: 'Muestra Forraje MS (kg/gr)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.grass),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Muestra Forraje Constante
              TextFormField(
                controller: _constanteController,
                decoration: InputDecoration(
                  labelText: 'Muestra Forraje Constante (kg/gr)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.grass),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Observaciones
              TextFormField(
                controller: _observacionesController,
                decoration: InputDecoration(
                  labelText: 'Observaciones (opcional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.notes),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[400],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveForm,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
