import 'dart:io';

String decimalToBase(int number, int base) {
  if (number == 0) return '0';
  const digits = '0123456789ABCDEF';
  bool isNegative = number < 0;
  int current = number.abs();
  final buffer = StringBuffer();

  while (current > 0) {
    int remainder = current % base;
    buffer.write(digits[remainder]);
    current ~/= base;
  }

  if (isNegative) {
    buffer.write('-');
  }

  return buffer.toString().split('').reversed.join();
}

int baseToDecimal(String rawInput, int base) {
  String cleaned = rawInput.trim().toUpperCase();
  if (cleaned.isEmpty) {
    throw const FormatException('Input kosong.');
  }

  bool isNegative = false;
  if (cleaned.startsWith('-')) {
    isNegative = true;
    cleaned = cleaned.substring(1);
  } else if (cleaned.startsWith('+')) {
    cleaned = cleaned.substring(1);
  }

  if (cleaned.isEmpty) {
    throw const FormatException('Digit tidak ditemukan.');
  }

  const digits = '0123456789ABCDEF';
  int result = 0;

  for (int i = 0; i < cleaned.length; i++) {
    String ch = cleaned[i];
    int value = digits.indexOf(ch);
    if (value < 0 || value >= base) {
      throw FormatException('Karakter "$ch" bukan untuk basis $base.');
    }
    result = result * base + value;
  }

  return isNegative ? -result : result;
}

void _konversiKeDesimal(int base, String labelBasis) {
  stdout.write('Masukin bilangan $labelBasis: ');
  final valueStr = stdin.readLineSync() ?? '';

  try {
    final decResult = baseToDecimal(valueStr, base);
    print('Hasil Desimal: $decResult');
  } on FormatException catch (e) {
    print('Error: ${e.message}');
  }
}

void main() {
  print('');
  print('Nama  : SHAFA RAMADHANI PUTRA CHEANE');
  print('NPM   : 11125022');
  print('Kelas : 2KA20');
  print('');

  while (true) {
    print('\nKONVERSI BASIS BILANGAN (DART CLI) ');
    print('1. Desimal ke Biner');
    print('2. Desimal ke Oktal');
    print('3. Desimal ke Heksadesimal');
    print('4. Biner ke Desimal');
    print('5. Oktal ke Desimal');
    print('6. Heksadesimal ke Desimal');
    print('0. Keluarr');
    stdout.write('Pilih menu: ');
    final choice = stdin.readLineSync()?.trim();

    if (choice == '0') {
      print('Program udah selesai.');
      break;
    } else if (choice == '1' || choice == '2' || choice == '3') {
      stdout.write('Masukkan bilangan desimal: ');
      final input = stdin.readLineSync()?.trim() ?? '';
      final dec = int.tryParse(input);

      if (dec == null) {
        print('Error: Masukkan bilangan bulat desimal yang bener.');
        continue;
      }

      if (choice == '1') {
        print('Hasil Biner       : ${decimalToBase(dec, 2)}');
      } else if (choice == '2') {
        print('Hasil Oktal       : ${decimalToBase(dec, 8)}');
      } else if (choice == '3') {
        print('Hasil Heksadesimal: ${decimalToBase(dec, 16)}');
      }
    } else if (choice == '4') {
      _konversiKeDesimal(2, 'biner');
    } else if (choice == '5') {
      _konversiKeDesimal(8, 'oktall');
    } else if (choice == '6') {
      _konversiKeDesimal(16, 'heksadesimal');
    } else {
      print('Pilihan menu tidak valid.');
    }
  }
}
