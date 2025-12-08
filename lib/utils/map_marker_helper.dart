import 'dart:ui' as ui;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapMarkerHelper {
  // Função que transforma o arquivo de imagem em um ícone redondo para o mapa
  static Future<BitmapDescriptor> getCustomMarker(String path) async {
    // 1. Carrega a imagem do arquivo
    final File markerImageFile = File(path);
    final Uint8List imageBytes = await markerImageFile.readAsBytes();

    // 2. Redimensiona e recorta (Processamento de Imagem)
    final ui.Codec codec = await ui.instantiateImageCodec(
      imageBytes,
      targetWidth: 150, // Tamanho do ícone no mapa (ajuste se quiser maior)
      targetHeight: 150,
    );
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ui.Image image = fi.image;

    // 3. Desenha um círculo (Canvas)
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..isAntiAlias = true;
    final double size = 150.0; // Mesmo tamanho do target acima

    // Desenha o recorte redondo
    final Path clipPath = Path()..addOval(Rect.fromLTWH(0, 0, size, size));
    canvas.clipPath(clipPath);
    
    // Desenha a imagem dentro do círculo
    paint.filterQuality = FilterQuality.high;
    canvas.drawImage(image, Offset.zero, paint);

    // Adiciona uma borda branca (opcional, fica bonito)
    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0 // Espessura da borda
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2, borderPaint);

    // 4. Converte tudo para o formato do Google Maps
    final ui.Image finalImage = await pictureRecorder.endRecording().toImage(size.toInt(), size.toInt());
    final ByteData? data = await finalImage.toByteData(format: ui.ImageByteFormat.png);
    
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }
} 