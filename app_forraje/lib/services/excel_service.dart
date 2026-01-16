import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../models/forraje_model.dart';

class ExcelService {
  static Future<String> exportToExcel(List<Forraje> forrajes) async {
    final excel = Excel.createExcel();
    final sheet = excel['Forrajes'];

    // Crear encabezados
    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Tipo de Forraje'),
      TextCellValue('Número de Muestreo'),
      TextCellValue('Peso Constante Bolsa (kg/gr)'),
      TextCellValue('Muestra Forraje Verde (kg/gr)'),
      TextCellValue('Muestra Forraje MS (kg/gr)'),
      TextCellValue('Muestra Forraje Constante (kg/gr)'),
      TextCellValue('Observaciones'),
      TextCellValue('Fecha de Registro'),
    ]);

    // Agregar datos
    for (var forraje in forrajes) {
      sheet.appendRow([
        TextCellValue(forraje.id?.toString() ?? ''),
        TextCellValue(forraje.tipoForraje),
        TextCellValue(forraje.numeroMuestreo.toString()),
        TextCellValue(forraje.pesoConstanteBolsa.toString()),
        TextCellValue(forraje.muestraForrajeVerde.toString()),
        TextCellValue(forraje.muestraForrajeSMS.toString()),
        TextCellValue(forraje.muestraForrajeConstante.toString()),
        TextCellValue(forraje.observaciones ?? ''),
        TextCellValue(DateFormat('dd/MM/yyyy').format(forraje.fechaRegistro)),
      ]);
    }

    // Guardar archivo
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'Forrajes_${DateFormat('ddMMyyyy').format(DateTime.now())}.xlsx';
    final file = File('${directory.path}/$fileName');

    await file.writeAsBytes(excel.encode()!);

    return file.path;
  }

  static Future<String> exportToExcelWithCustomPath(
      List<Forraje> forrajes, String customPath) async {
    final excel = Excel.createExcel();
    final sheet = excel['Forrajes'];

    // Crear encabezados
    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Tipo de Forraje'),
      TextCellValue('Número de Muestreo'),
      TextCellValue('Peso Constante Bolsa (kg/gr)'),
      TextCellValue('Muestra Forraje Verde (kg/gr)'),
      TextCellValue('Muestra Forraje MS (kg/gr)'),
      TextCellValue('Muestra Forraje Constante (kg/gr)'),
      TextCellValue('Observaciones'),
      TextCellValue('Fecha de Registro'),
    ]);

    // Agregar datos
    for (var forraje in forrajes) {
      sheet.appendRow([
        TextCellValue(forraje.id?.toString() ?? ''),
        TextCellValue(forraje.tipoForraje),
        TextCellValue(forraje.numeroMuestreo.toString()),
        TextCellValue(forraje.pesoConstanteBolsa.toString()),
        TextCellValue(forraje.muestraForrajeVerde.toString()),
        TextCellValue(forraje.muestraForrajeSMS.toString()),
        TextCellValue(forraje.muestraForrajeConstante.toString()),
        TextCellValue(forraje.observaciones ?? ''),
        TextCellValue(DateFormat('dd/MM/yyyy').format(forraje.fechaRegistro)),
      ]);
    }

    // Guardar archivo en la ruta personalizada
    final file = File(customPath);
    await file.writeAsBytes(excel.encode()!);

    return file.path;
  }
}
