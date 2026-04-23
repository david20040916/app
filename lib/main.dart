import 'package:flutter/material.dart';
import 'package:flutter_picker_plus/flutter_picker_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '我的通訊錄',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ContactFormPage(),
    );
  }
}

class ContactFormPage extends StatefulWidget {
  const ContactFormPage({super.key});

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _selectedDate = '';

  final Map<String, bool> _interests = {
    '球類運動': false,
    '游泳': false,
    '音樂': false,
    '看電影': false,
    '旅遊': false,
    '電腦遊戲': false,
  };

  String _resultText = '';

  void _showDatePicker() {
    Picker(
      adapter: DateTimePickerAdapter(
        type: PickerDateTimeType.kYMD,
        isNumberMonth: true,
        yearBegin: 1900,
        yearEnd: DateTime.now().year + 10,
      ),
      title: const Text("選擇日期"),
      cancelText: 'Cancel',
      confirmText: 'Confirm',
      onConfirm: (Picker picker, List value) {
        setState(() {
          DateTime dt = (picker.adapter as DateTimePickerAdapter).value!;
          _selectedDate = "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
        });
      },
    ).showModal(context);
  }

  void _submitForm() {
    List<String> selectedInterests = [];
    _interests.forEach((key, value) {
      if (value) {
        selectedInterests.add(key);
      }
    });

    setState(() {
      _resultText = '''
姓名: ${_nameController.text}
電話: ${_phoneController.text}
生日: $_selectedDate
興趣: ${selectedInterests.join('、')}
''';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的通訊錄'),
        backgroundColor: Colors.grey[300],
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '好友姓名',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: '電話號碼',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: _showDatePicker,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '好友生日',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedDate.isEmpty ? '請選擇日期' : _selectedDate),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              '好友興趣',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._interests.keys.map((String key) {
              return CheckboxListTile(
                title: Text(key),
                value: _interests[key],
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                onChanged: (bool? value) {
                  setState(() {
                    _interests[key] = value ?? false;
                  });
                },
              );
            }),
            const SizedBox(height: 24),

            Center(
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('確定'),
              ),
            ),
            const SizedBox(height: 32),

            if (_resultText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _resultText,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}