import 'dart:convert'; // Para convertir los datos JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Para hacer peticiones a internet

void main() {
  runApp(const MiAplicacion());
}

// -------------------------------------------------------------------------
// 1. MODELO DE DATOS: Adaptado para Mockapi.io
// -------------------------------------------------------------------------
class Universidad {
  final String nombre;
  final String sitioWeb;
  final String pais;

  Universidad({
    required this.nombre,
    required this.sitioWeb,
    required this.pais
  });

  // MODIFICADO: Ahora lee directamente los campos planos que genera Mockapi
  factory Universidad.fromJson(Map<String, dynamic> json) {
    return Universidad(
      nombre: json['name'] ?? 'Nombre no disponible',
      // Mockapi devuelve un String simple en 'website', ya no es una lista independiente
      sitioWeb: json['website'] ?? 'Sin sitio web',
      pais: json['country'] ?? 'Desconocido',
    );
  }
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buscador de Universidades Global',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PantallaBusqueda(),
    );
  }
}

class PantallaBusqueda extends StatefulWidget {
  const PantallaBusqueda({super.key});

  @override
  State<PantallaBusqueda> createState() => _PantallaBusquedaState();
}

class _PantallaBusquedaState extends State<PantallaBusqueda> {
  final TextEditingController _controladorPais = TextEditingController();
  List<Universidad> _listaUniversidades = [];
  bool _estaCargando = false;
  bool _busquedaIniciada = false;

  // -------------------------------------------------------------------------
  // COMUNICACIÓN: Lógica de red modificada para tu Mockapi
  // -------------------------------------------------------------------------
  Future<void> obtenerDatos(String pais) async {
    if (pais.trim().isEmpty) return;

    setState(() {
      _estaCargando = true;
      _busquedaIniciada = true;
    });

    // MODIFICADO: Tu URL real de Mockapi usando el parámetro de filtrado ?country=
    final url = Uri.parse('https://6a2ab09fb687a7d5cbc438d7.mockapi.io/universities?country=$pais');

    try {
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        List<dynamic> datosJson = json.decode(respuesta.body);

        setState(() {
          _listaUniversidades = datosJson
              .map((item) => Universidad.fromJson(item))
              .toList();
          _estaCargando = false;
        });
      } else {
        _mostrarError('Error al obtener datos del servidor');
      }
    } catch (e) {
      _mostrarError('No se pudo conectar a la red. Revisa tu internet.');
    }
  }

  void _mostrarError(String mensaje) {
    setState(() {
      _estaCargando = false;
      _listaUniversidades = [];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscador de Universidades Global'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controladorPais,
              decoration: const InputDecoration(
                labelText: 'Escribe un país para filtrar',
                hintText: 'Ejemplo: Peru, Canada, Spain',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.public),
              ),
              onSubmitted: (valor) => obtenerDatos(valor),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () => obtenerDatos(_controladorPais.text),
              icon: const Icon(Icons.search),
              label: const Text('BUSCAR UNIVERSIDADES'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _construirContenido(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirContenido() {
    if (_estaCargando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text('Buscando universidades...'),
          ],
        ),
      );
    }

    if (!_busquedaIniciada) {
      return const Center(
        child: Text(
          'Ingresa el nombre de un país para comenzar.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    if (_listaUniversidades.isEmpty) {
      return const Center(
        child: Text(
          'No se encontraron resultados para ese país.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );
    }

    return ListView.builder(
      itemCount: _listaUniversidades.length,
      itemBuilder: (context, index) {
        final universidad = _listaUniversidades[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: const Icon(Icons.school, color: Colors.blue),
            title: Text(
              universidad.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            // MODIFICADO: Muestra la URL directa y el país que configuraste en Mockapi
            subtitle: Text('${universidad.sitioWeb} • ${universidad.pais}'),
          ),
        );
      },
    );
  }
}