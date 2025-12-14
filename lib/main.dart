import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ScreenUtilInit ensures .w/.h/.sp are available and responsive.
    return ScreenUtilInit(
      designSize: const Size(
        390,
        844,
      ), // use your design base (iPhone 14 Pro dimensions are common)
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'AI Calculator',
          theme: ThemeData.dark(useMaterial3: true),
          home: const AICalculatorScreen(),
        );
      },
    );
  }
}


class AICalculatorScreen extends StatefulWidget {
  const AICalculatorScreen({Key? key}) : super(key: key);

  @override
  State<AICalculatorScreen> createState() => _AICalculatorScreenState();
}

class _AICalculatorScreenState extends State<AICalculatorScreen> {
  String _expression = '';
  String _result = '0';
  final List<String> _history = [];

  void _append(String value) {
    setState(() {
      if (_expression == '0' && value != '.') _expression = value;
      else _expression += value;
    });
  }

  void _clear() {
    setState(() {
      _expression = '';
      _result = '0';
    });
  }

  void _delete() {
    setState(() {
      if (_expression.isNotEmpty) _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _evaluate() {
    try {
      final exp = _expression.replaceAll('×', '*').replaceAll('÷', '/');
      Parser p = Parser();
      Expression expression = p.parse(exp);
      final ContextModel cm = ContextModel();
      double eval = expression.evaluate(EvaluationType.REAL, cm);
      setState(() {
        _result = eval.toString();
        _history.insert(0, '$_expression = $_result');
      });
    } catch (e) {
      setState(() {
        _result = 'Error';
      });
    }
  }

  Future<void> _askAI() async {
    final prompt = _expression.isEmpty ? 'What can you do?' : 'Explain this calculation: $_expression';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('AI Assistant (mock)'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              _expression.isEmpty
                  ? 'I can help with calculations, unit conversions, and explain steps. Try entering an expression and tap Ask AI.'
                  : 'Mock explanation for "$_expression": This expression will be evaluated by the calculator. Replace this with a real AI response from your server or an LLM API to provide step-by-step solutions and context-aware suggestions.',
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildButton(String label, {Color? color, double? fontSize, VoidCallback? onTap}) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(6.0.w),
        child: SizedBox(
          height: 64.h,
          child: ElevatedButton(
            onPressed: onTap ?? () => _onButtonPressed(label),
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? const Color(0xFF111827),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 2,
            ),
            child: Text(
              label,
              style: TextStyle(fontSize: fontSize ?? 20.sp, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  void _onButtonPressed(String label) {
    if (label == 'C') return _clear();
    if (label == '⌫') return _delete();
    if (label == '=') return _evaluate();
    _append(label);
  }

  @override
  Widget build(BuildContext context) {
    // Make sure ScreenUtil.init(...) is called in your app (usually in main.dart)
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
          child: Column(
            children: [
              // Top row: title and history
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)]),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.memory, color: Colors.white, size: 18),
                        SizedBox(width: 8.w),
                        Text('AI Calculator', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.sp)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _buildHistorySheet(),
                    ),
                    icon: const Icon(Icons.history, color: Colors.white),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Display area
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1220),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_expression.isEmpty ? 'Enter expression' : _expression,
                        style: TextStyle(color: Colors.white70, fontSize: 18.sp),
                        textAlign: TextAlign.right),
                    SizedBox(height: 12.h),
                    Text(_result, style: TextStyle(color: Colors.white, fontSize: 36.sp, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Expanded(
                  //   child: OutlinedButton(
                  //     onPressed: _askAI,
                  //     style: OutlinedButton.styleFrom(
                  //       side: const BorderSide(color: Colors.white12),
                  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  //       padding: EdgeInsets.symmetric(vertical: 14.h),
                  //     ),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  //         SizedBox(width: 8.w),
                  //         Text('Ask AI', style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w600)),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  // SizedBox(width: 8.w),
                  FloatingActionButton(
                    onPressed: () => setState(() {
                      _expression = '';
                      _result = '0';
                      _history.clear();
                    }),
                    backgroundColor: const Color(0xFF06B6D4),
                    child: const Icon(Icons.refresh, color: Colors.black),
                  ),
                ],
              ),

         Spacer(),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF071025),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(children: [
                      _buildButton('C', color: const Color(0xFFEF4444), onTap: _clear),
                      _buildButton('(', color: const Color(0xFF1F2937)),
                      _buildButton(')', color: const Color(0xFF1F2937)),
                      _buildButton('÷', color: const Color(0xFF06B6D4)),
                    ]),
                    Row(children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('×', color: const Color(0xFF06B6D4)),
                    ]),
                    Row(children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-', color: const Color(0xFF06B6D4)),
                    ]),
                    Row(children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+', color: const Color(0xFF06B6D4)),
                    ]),
                    Row(children: [
                      _buildButton('0', fontSize: 20.sp),
                      _buildButton('.', fontSize: 22.sp),
                      _buildButton('⌫', color: const Color(0xFF1F2937), onTap: _delete),
                      _buildButton('=', color: const Color(0xFF10B981), onTap: _evaluate),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySheet() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF071025),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8.r))),
          SizedBox(height: 12.h),
          Text('History', style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.w700)),
          SizedBox(height: 12.h),
          if (_history.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Text('No history yet', style: TextStyle(color: Colors.white54)),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _history.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final item = _history[index];
                  return ListTile(
                    title: Text(item, style: TextStyle(color: Colors.white70)),
                    onTap: () {
                      setState(() {
                        final parts = item.split(' = ');
                        _expression = parts[0];
                        _result = parts.length > 1 ? parts[1] : '0';
                        Navigator.pop(context);
                      });
                    },
                  );
                },
              ),
            ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _history.clear();
                    Navigator.pop(context);
                  }),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white12)),
                  child: const Text('Clear History', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
