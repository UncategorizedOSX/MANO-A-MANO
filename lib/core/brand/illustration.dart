import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Ilustraciones propias de la marca. Nunca se usan como imagen de una historia.
enum Illustration {
  historia('historia'),
  escribir('escribir'),
  brote('brote'),
  guardadas('guardadas'),
  busqueda('busqueda'),
  sinConexion('sin_conexion'),
  acompanar('acompanar');

  const Illustration(this.file);
  final String file;
  String get asset => 'assets/illustrations/$file.svg';
}

class IllustrationView extends StatelessWidget {
  const IllustrationView(this.illustration, {super.key, this.height = 160});
  final Illustration illustration;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.asset(
      illustration.asset,
      height: height,
      width: height * 1.2,
      fit: BoxFit.contain,
      placeholderBuilder: (_) => SizedBox(height: height, width: height * 1.2),
    ),
  );
}
