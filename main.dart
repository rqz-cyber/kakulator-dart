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
      throw FormatException('Karakter "$ch" tidak valid untuk basis $base.');
    }
    result = result * base + value;
  }

  return isNegative ? -result : result;
}

void main() {
  while (true) {
    print('\n=== KONVERSI BASIS BILANGAN (DART CLI) ===');
    print('1. Desimal -> Biner, Oktal, Heksadesimal');
    print('2. Biner / Oktal / Heksadesimal -> Desimal');
    print('0. Keluar');
    stdout.write('Pilih menu: ');
    final choice = stdin.readLineSync()?.trim();

    if (choice == '0') {
      print('Program selesai.');
      break;
    } else if (choice == '1') {
      stdout.write('Masukkan bilangan desimal: ');
      final input = stdin.readLineSync()?.trim() ?? '';
      final dec = int.tryParse(input);

      if (dec == null) {
        print('Error: Masukkan bilangan bulat desimal yang valid.');
        continue;
      }

      print('Biner       : ${decimalToBase(dec, 2)}');
      print('Oktal       : ${decimalToBase(dec, 8)}');
      print('Heksadesimal: ${decimalToBase(dec, 16)}');
    } else if (choice == '2') {
      print('Pilih basis asal: [2] Biner | [8] Oktal | [16] Heksadesimal');
      stdout.write('Basis asal: ');
      final parsedBase = int.tryParse(stdin.readLineSync()?.trim() ?? '');

      if (parsedBase == null ||
          (parsedBase != 2 && parsedBase != 8 && parsedBase != 16)) {
        print('Error: Basis harus 2, 8, atau 16.');
        continue;
      }

      final int base = parsedBase;
      stdout.write('Masukkan nilai bilangan: ');
      final valueStr = stdin.readLineSync() ?? '';

      try {
        final decResult = baseToDecimal(valueStr, base);
        print('Hasil Desimal: $decResult');
      } on FormatException catch (e) {
        print('Error: ${e.message}');
      }
    } else {
      print('Pilihan menu tidak valid.');
    }
  }
}