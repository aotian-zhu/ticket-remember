import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const TicketApp());
}

class TicketApp extends StatelessWidget {
  const TicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '昨日门票',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // slate-900
        fontFamily: 'Space Grotesk',
      ),
      home: const TicketScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> with TickerTickerProviderStateMixin {
  // 陀螺仪角度
  double _rx = 0.0;
  double _ry = 0.0;
  StreamSubscription<GyroscopeEvent>? _gyroSubscription;

  // 动画状态
  bool _isTorn = false;
  late AnimationController _tearController;
  late Animation<double> _tearAnimation;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    // 监听陀螺仪数据
    _gyroSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      if (_isTorn) return;
      setState(() {
        // 使用阻尼平滑角度 (简单的累加+衰减)
        _rx += event.x * 0.05;
        _ry += event.y * 0.05;
        
        // 限制最大倾斜角度
        _rx = _rx.clamp(-0.25, 0.25);
        _ry = _ry.clamp(-0.25, 0.25);
      });
    });

    // 定期衰减角度（回正）
    Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isTorn) return;
      setState(() {
        _rx *= 0.95;
        _ry *= 0.95;
      });
    });

    // 撕开动画
    _tearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _tearAnimation = CurvedAnimation(
      parent: _tearController,
      curve: const Cubic(0.3, -0.2, 0.2, 1.2),
    );

    // 震动动画
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void dispose() {
    _gyroSubscription?.cancel();
    _tearController.dispose();
    _shakeController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // 纯 Dart 内存生成撕纸音效 WAV
  Uint8List _generateTearSoundWav() {
    const int sampleRate = 44100;
    const double duration = 0.5;
    final int numSamples = (sampleRate * duration).toInt();
    
    final int dataSize = numSamples * 2;
    final int fileSize = 36 + dataSize;
    
    final ByteData buffer = ByteData(44 + dataSize);
    
    // RIFF header
    buffer.setUint8(0, 0x52); // 'R'
    buffer.setUint8(1, 0x49); // 'I'
    buffer.setUint8(2, 0x46); // 'F'
    buffer.setUint8(3, 0x46); // 'F'
    buffer.setUint32(4, fileSize, Endian.little);
    
    buffer.setUint8(8, 0x57); // 'W'
    buffer.setUint8(9, 0x41); // 'A'
    buffer.setUint8(10, 0x56); // 'E'
    buffer.setUint8(11, 0x45); // 'E' -> Wait, 'W','A','V','E'
    buffer.setUint8(10, 0x56); // 'V'
    
    // fmt chunk
    buffer.setUint8(12, 0x66); // 'f'
    buffer.setUint8(13, 0x6D); // 'm'
    buffer.setUint8(14, 0x74); // 't'
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // byte rate
    buffer.setUint16(32, 2, Endian.little); // block align
    buffer.setUint16(34, 16, Endian.little); // bits per sample
    
    // data chunk
    buffer.setUint8(36, 0x64); // 'd'
    buffer.setUint8(37, 0x61); // 'a'
    buffer.setUint8(38, 0x74); // 't'
    buffer.setUint8(39, 0x61); // 'a'
    buffer.setUint32(40, dataSize, Endian.little);
    
    final math.Random rand = math.Random();
    
    double lastVal1 = 0.0;
    double lastVal2 = 0.0;
    
    for (int i = 0; i < numSamples; i++) {
      double progress = i / numSamples;
      double noise = rand.nextDouble() * 2 - 1.0;
      double randomRoughness = rand.nextDouble() * 0.5 + 0.5;
      
      double envelope = 0.0;
      if (progress < 0.1) {
        envelope = progress / 0.1;
      } else if (progress < 0.7) {
        envelope = 1.0 - ((progress - 0.1) / 0.6) * 0.3;
      } else {
        envelope = 0.7 * math.pow(1 - (progress - 0.7) / 0.3, 2);
      }
      
      double sample = noise * envelope * randomRoughness * 1.5;
      
      // 低通滤波模拟纸张的沉闷感
      double alpha = 0.15; 
      lastVal1 = lastVal1 + alpha * (sample - lastVal1);
      lastVal2 = lastVal2 + alpha * (lastVal1 - lastVal2);
      
      sample = lastVal2;
      
      if (sample > 1.0) sample = 1.0;
      if (sample < -1.0) sample = -1.0;
      
      int intSample = (sample * 32767).toInt();
      buffer.setInt16(44 + i * 2, intSample, Endian.little);
    }
    
    return buffer.buffer.asUint8List();
  }

  void _handleArchive() async {
    if (_isTorn) {
      // 撤销
      setState(() {
        _isTorn = false;
      });
      _tearController.reverse();
      return;
    }

    setState(() {
      _isTorn = true;
    });

    // 播放自合成的撕纸音效
    final wavBytes = _generateTearSoundWav();
    await _audioPlayer.play(BytesSource(wavBytes));

    // 触发设备震动 (Taptic Engine 模拟撕裂感)
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 150, amplitude: 200);
    }

    // 播放动画
    _shakeController.forward(from: 0);
    _tearController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // 构建 3D 矩阵
    final Matrix4 transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001) // 视距
      ..rotateX(_rx)
      ..rotateY(_ry);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _shakeAnimation,
                  builder: (context, child) {
                    final shakeOffset = math.sin(_shakeAnimation.value * math.pi * 6) * 4;
                    return Transform(
                      transform: transform,
                      alignment: FractionalOffset.center,
                      child: Transform.translate(
                        offset: Offset(shakeOffset, 0),
                        child: child,
                      ),
                    );
                  },
                  child: _buildTicket(context),
                ),
              ),
            ),
            
            // 归档按钮
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: ElevatedButton.icon(
                onPressed: _handleArchive,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: const BorderSide(color: Color(0xFF334155)),
                  ),
                  elevation: 10,
                ),
                icon: Icon(_isTorn ? Icons.undo : Icons.archive_outlined),
                label: Text(
                  _isTorn ? '撤销撕除' : '归档存证',
                  style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicket(BuildContext context) {
    const double ticketWidth = 340;
    const double ticketHeight = 160;
    const double stubWidthRatio = 0.28;

    return SizedBox(
      width: ticketWidth,
      height: ticketHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. 主票 (左侧 72%)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: ticketWidth * (1 - stubWidthRatio),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black45, blurRadius: 20, offset: Offset(0, 10)),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                child: Stack(
                  children: [
                    // 背景海报图
                    Positioned.fill(
                      child: Image.asset(
                        'assets/poster.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (context, error, stackTrace) => Container(color: Colors.black26),
                      ),
                    ),
                    // 渐变遮罩
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF1E293B).withOpacity(0.95),
                              const Color(0xFF1E293B).withOpacity(0.4),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),
                    // 主票内容
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("YESTERDAY'S TICKET", style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.white70)),
                                  Text("昨日门票 / 音乐现场存证", style: TextStyle(fontSize: 9, color: Colors.white54)),
                                ],
                              ),
                              Icon(Icons.airplane_ticket, color: Colors.white30, size: 20),
                            ],
                          ),
                          const Spacer(),
                          const Text("CHEN CHUSHENG", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.1, color: Colors.white)),
                          const Text("荒芜之境 巡回演唱会", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70)),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildMeta("DATE", "2026.06.20"),
                              _buildMeta("TIME", "19:00 PM"),
                              _buildMeta("VENUE", "JINAN"),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. 副券 (右侧 28%)
          AnimatedBuilder(
            animation: _tearAnimation,
            builder: (context, child) {
              // 撕落物理轨迹计算
              final double progress = _tearAnimation.value;
              final double translateY = progress * 150;
              final double rotateZ = progress * 0.2; // 约12度
              final double scale = 1.0 - (progress * 0.1);

              return Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: ticketWidth * stubWidthRatio,
                child: Transform(
                  alignment: Alignment.topLeft,
                  transform: Matrix4.identity()
                    ..translate(0.0, translateY, 0.0)
                    ..rotateZ(rotateZ)
                    ..scale(scale),
                  child: Opacity(
                    opacity: 1.0 - progress, // 逐渐变透明
                    child: child,
                  ),
                ),
              );
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RotatedBox(
                          quarterTurns: 3,
                          child: Text("ADMIT ONE", style: TextStyle(fontSize: 8, letterSpacing: 2, color: Colors.white30, fontWeight: FontWeight.bold)),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("SEAT / ROW", style: TextStyle(fontSize: 8, color: Colors.white54, fontWeight: FontWeight.bold)),
                            Text("A-042", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF38BDF8))),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("PRICE", style: TextStyle(fontSize: 8, color: Colors.white54, fontWeight: FontWeight.bold)),
                        Text("¥ 1,380.00", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 条形码占位符
                        Container(height: 20, width: double.infinity, color: Colors.white24, margin: EdgeInsets.only(bottom: 4)),
                        Text("NO. 8923 7498 2374", style: TextStyle(fontSize: 6, color: Colors.white30, fontFamily: 'monospace')),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),

          // 3. 撕裂虚线与打孔
          Positioned(
            left: ticketWidth * (1 - stubWidthRatio) - 1,
            top: 0,
            bottom: 0,
            width: 2,
            child: CustomPaint(painter: DashedLinePainter()),
          ),
          Positioned(
            left: ticketWidth * (1 - stubWidthRatio) - 10,
            top: -10,
            child: Container(width: 20, height: 20, decoration: BoxDecoration(color: const Color(0xFF0F172A), shape: BoxShape.circle)),
          ),
          Positioned(
            left: ticketWidth * (1 - stubWidthRatio) - 10,
            bottom: -10,
            child: Container(width: 20, height: 20, decoration: BoxDecoration(color: const Color(0xFF0F172A), shape: BoxShape.circle)),
          ),
          
          // 4. 镭射光影层 (随角度变化)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([]),
                builder: (context, child) {
                  // 根据倾斜角度计算镭射亮度与位置
                  final double intensity = (_rx.abs() + _ry.abs()) * 2.0;
                  final double alignX = (_ry * 2).clamp(-1.0, 1.0);
                  final double alignY = (_rx * 2).clamp(-1.0, 1.0);
                  
                  return Opacity(
                    opacity: (intensity * 1.5).clamp(0.0, 0.6),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment(alignX - 1, alignY - 1),
                          end: Alignment(alignX + 1, alignY + 1),
                          colors: [
                            Colors.transparent,
                            Colors.cyanAccent.withOpacity(0.5),
                            Colors.purpleAccent.withOpacity(0.5),
                            Colors.yellowAccent.withOpacity(0.5),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeta(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 8, color: Colors.white54, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
      
    double dashHeight = 5, dashSpace = 5, startY = 12;
    while (startY < size.height - 12) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
