import 'package:flutter/material.dart';
import '../models/forraje_model.dart';
import '../services/database_service.dart';

class FormScreen extends StatefulWidget {
  final Forraje? forraje;

  const FormScreen({super.key, this.forraje});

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
  late TextEditingController _tipoForrajeCustomController;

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
    _tipoForrajeCustomController = TextEditingController();

    // Si es edición, cargar los datos
    if (widget.forraje != null) {
      final tipoGuardado = widget.forraje!.tipoForraje;

      // Si el tipo está en la lista predefinida, usarlo
      if (_tiposForraje.contains(tipoGuardado)) {
        _tipoForraje = tipoGuardado;
      } else {
        // Si no está en la lista, es personalizado: usar "Otro"
        _tipoForraje = 'Otro';
        _tipoForrajeCustomController.text = tipoGuardado;
      }

      _numeroMuestreoController.text =
          widget.forraje!.numeroMuestreo.toString();
      _pesoConstanteController.text =
          widget.forraje!.pesoConstanteBolsa.toString();
      _verdeController.text = widget.forraje!.muestraForrajeVerde.toString();
      _smsController.text = widget.forraje!.muestraForrajeSMS.toString();
      _constanteController.text =
          widget.forraje!.muestraForrajeConstante.toString();
      _observacionesController.text = widget.forraje!.observaciones ?? '';
    } else {
      // Si es nuevo, inicializar con el primer tipo de la lista
      _tipoForraje = _tiposForraje.first;
    }
  }

  @override
  void dispose() {
    _numeroMuestreoController.dispose();
    _pesoConstanteController.dispose();
    _verdeController.dispose();
    _smsController.dispose();
    _constanteController.dispose();
    _observacionesController.dispose();
    _tipoForrajeCustomController.dispose();
    super.dispose();
  }

  List<DropdownMenuItem<String>> _buildDropdownItems() {
    // Verificar que no haya duplicados
    final values = _tiposForraje;
    assert(
      values.toSet().length == values.length,
      'Hay valores duplicados en _tiposForraje: $values',
    );

    return _tiposForraje.map((tipo) {
      return DropdownMenuItem(
        value: tipo,
        child: Text(tipo),
      );
    }).toList();
  }

  void _saveForm() async {
    if (_formKey.currentState!.validate() && _tipoForraje != null) {
      // Usar el tipo personalizado si es "Otro", sino usar el seleccionado
      String tipoForraje = _tipoForraje == 'Otro'
          ? _tipoForrajeCustomController.text
          : _tipoForraje!;

      final forraje = Forraje(
        id: widget.forraje?.id,
        tipoForraje: tipoForraje,
        numeroMuestreo: int.parse(_numeroMuestreoController.text),
        pesoConstanteBolsa: double.parse(_pesoConstanteController.text),
        muestraForrajeVerde: double.parse(_verdeController.text),
        muestraForrajeSMS: double.parse(_smsController.text),
        muestraForrajeConstante: double.parse(_constanteController.text),
        observaciones: _observacionesController.text.isEmpty
            ? null
            : _observacionesController.text,
        fechaRegistro: widget.forraje?.fechaRegistro ?? DateTime.now(),
      );

      try {
        if (widget.forraje != null) {
          // Editar existente
          await _dbService.updateForraje(forraje);
          if (mounted) {
            Navigator.pop(context, true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Registro actualizado exitosamente'),
                duration: Duration(seconds: 2),
                backgroundColor: Color(0xFF2E7D32),
              ),
            );
          }
        } else {
          // Crear nuevo
          await _dbService.insertForraje(forraje);
          if (mounted) {
            Navigator.pop(context, true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Registro guardado exitosamente'),
                duration: Duration(seconds: 2),
                backgroundColor: Color(0xFF2E7D32),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al guardar: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.forraje != null ? 'Editar Registro' : 'Nuevo Registro',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.grass,
                        size: 40,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Formulario de Forraje',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: const Color(0xFF5D4037),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Completa toda la información del muestreo',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Si es edición, mostrar información del registro
              if (widget.forraje != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    border:
                        Border.all(color: const Color(0xFFFF9800), width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFFFF9800),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Editando registro',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE65100),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${widget.forraje!.id} • Creado: ${widget.forraje!.fechaRegistro.day}/${widget.forraje!.fechaRegistro.month}/${widget.forraje!.fechaRegistro.year}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFBF360C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Sección 1: Tipo de Forraje
              _buildSectionTitle('Tipo de Forraje'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _tipoForraje, // Siempre usa el valor de _tipoForraje
                hint: const Text('Selecciona el tipo de forraje'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.spa),
                ),
                items: _buildDropdownItems(),
                onChanged: (value) {
                  setState(() {
                    _tipoForraje = value;
                    if (value != 'Otro') {
                      _tipoForrajeCustomController.clear();
                    }
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona un tipo de forraje';
                  }
                  return null;
                },
              ),
              if (_tipoForraje == 'Otro') ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tipoForrajeCustomController,
                  decoration: const InputDecoration(
                    labelText: 'Especifica el tipo de forraje',
                    prefixIcon: Icon(Icons.edit),
                    hintText: 'Ej: Pasto Kikuyo, Trébol Blanco, etc.',
                  ),
                  validator: (value) {
                    if (_tipoForraje == 'Otro' &&
                        (value == null || value.isEmpty)) {
                      return 'Este campo es requerido';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 24),

              // Sección 2: Datos de Muestreo
              _buildSectionTitle('Datos de Muestreo'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _numeroMuestreoController,
                decoration: const InputDecoration(
                  labelText: 'Número de Muestreo',
                  prefixIcon: Icon(Icons.tag),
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
              const SizedBox(height: 24),

              // Sección 3: Medidas
              _buildSectionTitle('Medidas del Forraje'),
              const SizedBox(height: 12),
              _buildInputRow(
                label: 'Peso Bolsa (kg/gr)',
                controller: _pesoConstanteController,
                icon: Icons.scale,
              ),
              const SizedBox(height: 16),
              _buildInputRow(
                label: 'Verde (kg/gr)',
                controller: _verdeController,
                icon: Icons.eco,
              ),
              const SizedBox(height: 16),
              _buildInputRow(
                label: 'MS (kg/gr)',
                controller: _smsController,
                icon: Icons.grass,
              ),
              const SizedBox(height: 16),
              _buildInputRow(
                label: 'Constante (kg/gr)',
                controller: _constanteController,
                icon: Icons.grass,
              ),
              const SizedBox(height: 24),

              // Sección 4: Observaciones
              _buildSectionTitle('Observaciones'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Notas adicionales (opcional)',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                minLines: 3,
              ),
              const SizedBox(height: 32),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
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
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF5D4037),
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildInputRow({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Este campo es requerido';
        }
        if (double.tryParse(value) == null) {
          return 'Ingresa un número válido';
        }
        return null;
      },
    );
  }
}
