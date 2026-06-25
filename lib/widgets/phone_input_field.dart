import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final String? countryCode;
  final Function(String)? onChanged;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.countryCode,
    this.onChanged,
  });

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  String _selectedCountryCode = '+7';
  late MaskTextInputFormatter _maskFormatter;
  final Map<String, String> _countryMasks = {
    '+7': '+7 (###) ###-##-##',
    '+375': '+375 ## ###-##-##',
    '+972': '+972 ## ###-##-##',
    '+1': '+1 (###) ###-####',
    '+44': '+44 ## #### ####',
    '+49': '+49 ### ### ####',
    '+33': '+33 # ## ## ## ##',
    '+86': '+86 ### #### ####',
    '+90': '+90 (###) ### ####',
  };

  final Map<String, String> _countryNames = {
    '+7': 'Россия',
    '+375': 'Беларусь',
    '+972': 'Израиль',
    '+1': 'США/Канада',
    '+44': 'Великобритания',
    '+49': 'Германия',
    '+33': 'Франция',
    '+86': 'Китай',
    '+90': 'Турция',
  };

  @override
  void initState() {
    super.initState();
    _selectedCountryCode = widget.countryCode ?? '+7';
    _updateMask();
  }

  void _updateMask() {
    final mask = _countryMasks[_selectedCountryCode] ?? '+7 (###) ###-##-##';
    _maskFormatter = MaskTextInputFormatter(
      mask: mask,
      filter: {"#": RegExp(r'[0-9]')},
      type: MaskAutoCompletionType.lazy,
    );
    if (widget.controller.text.isNotEmpty) {
      final formatted = _maskFormatter.maskText(widget.controller.text.replaceAll(RegExp(r'[^0-9]'), ''));
      widget.controller.text = formatted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCountryCode,
                    icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                    iconSize: 24,
                    elevation: 16,
                    style: const TextStyle(color: Colors.black87, fontSize: 14),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCountryCode = newValue!;
                        _updateMask();
                        widget.controller.clear();
                        if (widget.onChanged != null) {
                          widget.onChanged!('');
                        }
                      });
                    },
                    items: _countryMasks.keys.map<DropdownMenuItem<String>>((String code) {
                      return DropdownMenuItem<String>(
                        value: code,
                        child: Row(
                          children: [
                            Text(code, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 4),
                            Text(
                              _countryNames[code] ?? '',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  inputFormatters: [_maskFormatter],
                  keyboardType: TextInputType.phone,
                  onChanged: (value) {
                    if (widget.onChanged != null) {
                      widget.onChanged!(value);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: _countryMasks[_selectedCountryCode]?.replaceAll('#', 'X') ?? '+7 (XXX) XXX-XX-XX',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(
            _countryNames[_selectedCountryCode] ?? 'Россия',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}