import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const _height = 220.0;

class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.names,
    required this.goal,
    required this.selected,
    required this.onSelect,
  });

  final List<int> values;
  final List<String> labels;
  final List<String> names;
  final int goal;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // The goal is at least 1, so the scale is never zero.
    final top = values.fold(goal, max).toDouble();
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == selected,
                        label: '${names[i]}: Rs ${values[i]}',
                        child: GestureDetector(
                          key: Key('bar-$i'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: values[i] / top * (_height - 4),
                                decoration: BoxDecoration(
                                  color: values[i] >= goal ? teal : belowGoal,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                  border: i == selected ? Border.all(color: ink, width: 2) : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: goal / top * (_height - 4),
                child: const IgnorePointer(child: CustomPaint(size: Size(double.infinity, 2), painter: _Dashes())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final label in labels)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: const TextStyle(fontSize: 12, color: muted)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = goalLine
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 1), Offset(min(x + 6, size.width), 1), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes oldDelegate) => false;
}
