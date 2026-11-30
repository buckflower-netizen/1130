import 'package:flutter/material.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';

/// Screen for creating and attaching a new [SoundRecord] to a [PlaceSpot].
class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key, required this.store, this.initialPlace});

  final SoundTrapStore store;
  final PlaceSpot? initialPlace;

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _songCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _memoCtrl = TextEditingController();
  late PlaceSpot _selectedPlace;
  int _selectedColor = 0xFF3B82F6;

  static const _palette = [
    0xFF3B82F6,
    0xFF2563EB,
    0xFF0EA5E9,
    0xFF6366F1,
    0xFF10B981,
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlace = widget.initialPlace ?? widget.store.places.first;
  }

  @override
  void dispose() {
    _songCtrl.dispose();
    _artistCtrl.dispose();
    _memoCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.store.addRecord(
      place: _selectedPlace,
      songTitle: _songCtrl.text,
      artist: _artistCtrl.text,
      memo: _memoCtrl.text,
      colorValue: _selectedColor,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const SoundTrapBrandLogo(fontSize: 20),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '이 장소에 음악 남기기',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PlaceSpot>(
              initialValue: _selectedPlace,
              decoration: _inputDecoration('장소 선택'),
              items: widget.store.places
                  .map(
                    (place) =>
                        DropdownMenuItem(value: place, child: Text(place.name)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedPlace = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _songCtrl,
              decoration: _inputDecoration('노래 제목'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '노래 제목을 입력해주세요.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _artistCtrl,
              decoration: _inputDecoration('아티스트'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '아티스트를 입력해주세요.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _memoCtrl,
              maxLines: 3,
              decoration: _inputDecoration('이 장소에서의 감성 메모'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '메모를 입력해주세요.' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              '분위기 색상',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _palette.map((hex) {
                final selected = hex == _selectedColor;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedColor = hex),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF111827)
                              : Colors.white,
                          width: selected ? 3 : 2,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  '기록 등록하기',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
    );
  }
}
