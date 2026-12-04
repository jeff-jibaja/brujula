import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Saca el texto de un estado de cuenta (PDF sin contraseña, o foto) para
/// que [EstadoCuentaParser] lo analice. Todo corre en el teléfono.
class TextoExtractorDataSource {
  Future<String> extraerTexto(File archivo) async {
    final esPdf = archivo.path.toLowerCase().endsWith('.pdf');
    return esPdf ? _extraerDePdf(archivo) : _extraerDeImagen(archivo);
  }

  Future<String> _extraerDePdf(File archivo) async {
    final documento = PdfDocument(inputBytes: await archivo.readAsBytes());
    try {
      return PdfTextExtractor(documento).extractText();
    } finally {
      documento.dispose();
    }
  }

  Future<String> _extraerDeImagen(File archivo) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final resultado = await recognizer
          .processImage(InputImage.fromFilePath(archivo.path));
      return resultado.text;
    } finally {
      await recognizer.close();
    }
  }
}
