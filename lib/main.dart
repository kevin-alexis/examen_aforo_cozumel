import 'package:flutter/material.dart';

void main() {
  runApp(const Semaforo());
}

class Semaforo extends StatelessWidget {
  const Semaforo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo - Ferry Cozumel',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PantallaSemaforo(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PantallaSemaforo extends StatefulWidget {
  const PantallaSemaforo({super.key});

  @override
  State<PantallaSemaforo> createState() => _PantallaSemaforoState();
}

class _PantallaSemaforoState extends State<PantallaSemaforo> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> todoList = [
    {"cantidad": 3, "isEntrada": true},
    {"cantidad": 2, "isEntrada": false},
    {"cantidad": 4, "isEntrada": true},
  ];

  String _colorActivo = "verde";
  int _capacidadUsada = 5;
  int _capacidadMaxima = 800;
  bool _aplicado = false;

  void _entradaSalida(int cantidad, bool isEntrada) {
    if (cantidad == 0 && !isEntrada) {
      setState(() {
        _colorActivo = "verde";
        todoList.insert(0, {"cantidad": _capacidadUsada, "isEntrada": false});
        _capacidadUsada = 0;
      });
      return;
    }

    if (isEntrada && (_capacidadUsada + cantidad > _capacidadMaxima)) {
      return;
    }
    if (!isEntrada && (_capacidadUsada - cantidad < 0)) {
      return;
    }

    setState(() {
      if (isEntrada) {
        _capacidadUsada += cantidad;
      } else {
        _capacidadUsada -= cantidad;
        if (_capacidadUsada < 0) _capacidadUsada = 0;
      }

      double porcentajeUso = (_capacidadMaxima == 0)
          ? 0
          : (_capacidadUsada / _capacidadMaxima) * 100;

      if (porcentajeUso >= 90) {
        _colorActivo = "rojo";
      } else if (porcentajeUso >= 60) {
        _colorActivo = "amarillo";
      } else {
        _colorActivo = "verde";
      }

      todoList.insert(0, {"cantidad": cantidad, "isEntrada": isEntrada});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Control de Aforo - Ferry Cozumel"),
      ),
      body: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 200,
            child: Image.network(
              'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/12/ce/b5/39/mas-eficiente-y-un-nuevo.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: "Capacidad Máxima"),
                          controller: _controller,
                          keyboardType: TextInputType.number,
                          enabled: !_aplicado,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => setState(() {
                          if (_controller.text.isEmpty) return;

                          if(_controller.text.contains('.')) {
                            _controller.text = _controller.text.split('.').first;
                          }
                          _capacidadUsada = 0;
                          _capacidadMaxima = int.tryParse(_controller.text) ?? 0;
                          _controller.clear();   
                          _aplicado = true;                                                                  

                        }),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _aplicado ? const Color.fromARGB(255, 160, 160, 160) : null,
                        ),
                        child: const Text("Aplicar"),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        "Aforo: ${_capacidadUsada.toInt()} / ${_capacidadMaxima.toInt()}",
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: (_capacidadMaxima == 0)
                            ? 0
                            : _capacidadUsada / _capacidadMaxima,
                        minHeight: 20,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          (_colorActivo == "rojo")
                              ? Colors.red
                              : (_colorActivo == "amarillo")
                                  ? Colors.yellow
                                  : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      _buildLuz(Colors.red, _colorActivo == "rojo"),
                      _buildLuz(Colors.yellow, _colorActivo == "amarillo"),
                      _buildLuz(Colors.green, _colorActivo == "verde"),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () => _entradaSalida(1, true),
                        child: const Text("+1"),
                      ),
                      ElevatedButton(
                        onPressed: () => _entradaSalida(2, true),
                        child: const Text("+2"),
                      ),
                      ElevatedButton(
                        onPressed: () => _entradaSalida(5, true),
                        child: const Text("+5"),
                      ),
                      IconButton(
                        onPressed: () => _entradaSalida(0, false),
                        icon: const Icon(Icons.refresh),
                      ),
                      ElevatedButton(
                        onPressed: () => _entradaSalida(1, false),
                        child: const Text("-1"),
                      ),
                      ElevatedButton(
                        onPressed: () => _entradaSalida(5, false),
                        child: const Text("-5"),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: todoList.length,
                      itemBuilder: (context, index) {
                        final item = todoList[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 0),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: item["isEntrada"]
                                ? Colors.green[100]
                                : Colors.red[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item["isEntrada"]
                                ? "Entrada: +${item["cantidad"]}"
                                : "Salida: -${item["cantidad"]}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildLuz(Color color, bool encendida) {
  return Container(
    width: 80,
    height: 80,
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: encendida ? color : color.withOpacity(0.3),
      border: Border.all(color: Colors.black, width: 2),
    ),
  );
}
