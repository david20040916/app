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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _selectedDate = '';
  int? _editingIndex;

  // 儲存興趣的 Checkbox 狀態
  final Map<String, bool> _interests = {
    '球類運動': false,
    '游泳': false,
    '音樂': false,
    '看電影': false,
    '旅遊': false,
    '電腦遊戲': false,
  };

  final List<Map<String, dynamic>> _contacts = [];

  // 呼叫 flutter_picker_plus 顯示日期選擇器
  void _showDatePicker() {
    Picker(
      adapter: DateTimePickerAdapter(
        type: PickerDateTimeType.kYMD,
        isNumberMonth: true,
        yearBegin: 1900,
        yearEnd: DateTime.now().year + 10,
      ),
      title: const Text("選擇日期"),
      cancelText: '取消',
      confirmText: '確認',
      onConfirm: (Picker picker, List value) {
        setState(() {
          final DateTime dt = (picker.adapter as DateTimePickerAdapter).value!;
          _selectedDate =
              "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
        });
      },
    ).showModal(context);
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _phoneController.clear();
    setState(() {
      _selectedDate = '';
      _editingIndex = null;
      _interests.updateAll((key, value) => false);
    });
  }

  String _selectedInterestsText() {
    final List<String> selectedInterests = _interests.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    return selectedInterests.isEmpty ? '無' : selectedInterests.join('、');
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請先選擇好友生日')),
      );
      return;
    }

    final Map<String, dynamic> contact = {
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'birthday': _selectedDate,
      'interests': _interests.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList(),
    };

    setState(() {
      if (_editingIndex == null) {
        _contacts.add(contact);
      } else {
        _contacts[_editingIndex!] = contact;
      }
    });

    final bool isEditing = _editingIndex != null;
    _clearForm();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditing ? '聯絡人已更新' : '聯絡人已新增')),
    );
  }

  void _editContact(int index) {
    final contact = _contacts[index];
    _nameController.text = contact['name'] as String;
    _phoneController.text = contact['phone'] as String;
    final List interests = contact['interests'] as List;
    setState(() {
      _selectedDate = contact['birthday'] as String;
      _editingIndex = index;
      _interests.updateAll((key, value) => interests.contains(key));
    });
  }

  void _deleteContact(int index) {
    final bool shouldClear = _editingIndex == index;
    setState(() {
      _contacts.removeAt(index);
      if (_editingIndex != null && _editingIndex! > index) {
        _editingIndex = _editingIndex! - 1;
      }
    });
    if (shouldClear) {
      _clearForm();
    }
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
        backgroundColor: Colors.grey[300], // 模擬作業圖片上的灰色標題列
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 好友姓名 (TextFormField)
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '好友姓名',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '請輸入好友姓名';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. 電話號碼 (TextFormField)
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '電話號碼',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return '請輸入電話號碼';
                  final digitsOnly = text.replaceAll(RegExp(r'\D'), '');
                  if (digitsOnly.length < 8) return '電話號碼格式不正確';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. 好友生日 (使用 InkWell 觸發 flutter_picker_plus)
              InkWell(
                onTap: _showDatePicker,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '好友生日',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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

              // 4. 好友興趣 (Checkbox 群組)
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

              // 5. 操作按鈕
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      child: Text(_editingIndex == null ? '新增' : '更新'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearForm,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      child: const Text('清空'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (_editingIndex != null)
                Text(
                  '目前正在編輯第 ${_editingIndex! + 1} 筆聯絡人',
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              if (_editingIndex != null) const SizedBox(height: 12),

              const Divider(),
              const SizedBox(height: 12),

              // 6. 顯示聯絡人列表
              const Text(
                '聯絡人清單',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              if (_contacts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('尚未新增任何聯絡人'),
                )
              else
                ...List.generate(_contacts.length, (index) {
                  final contact = _contacts[index];
                  final List interests = contact['interests'] as List;
                  final String interestsText =
                      interests.isEmpty ? '無' : interests.join('、');
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${contact['name']}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('電話: ${contact['phone']}'),
                          Text('生日: ${contact['birthday']}'),
                          Text('興趣: $interestsText'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () => _editContact(index),
                                icon: const Icon(Icons.edit, size: 18),
                                label: const Text('編輯'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => _deleteContact(index),
                                icon: const Icon(Icons.delete, size: 18),
                                label: const Text('刪除'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              if (_nameController.text.isNotEmpty ||
                  _phoneController.text.isNotEmpty ||
                  _selectedDate.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '預覽: ${_nameController.text} / ${_phoneController.text} / '
                    '${_selectedDate.isEmpty ? '未選生日' : _selectedDate} / '
                    '興趣: ${_selectedInterestsText()}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}