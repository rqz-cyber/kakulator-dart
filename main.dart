import 'dart:io';
import 'dart:typed_data';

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

String decimalToTwosComplement(int number, int bits) {
  if (bits != 8 && bits != 16 && bits != 32) {
    throw const FormatException('Lebar bit harus 8, 16, atau 32.');
  }

  final int minVal = -(1 << (bits - 1));
  final int maxVal = (1 << (bits - 1)) - 1;
  if (number < minVal || number > maxVal) {
    throw FormatException('Angka $number di luar rentang $bits-bit ($minVal s.d. $maxVal).');
  }

  final int mask = (1 << bits) - 1;
  return (number & mask).toRadixString(2).padLeft(bits, '0');
}

int twosComplementToDecimal(String rawBinary, int bits) {
  if (bits != 8 && bits != 16 && bits != 32) {
    throw const FormatException('Lebar bit harus 8, 16, atau 32.');
  }

  final cleaned = rawBinary.trim().replaceAll('_', '').replaceAll(' ', '');
  if (cleaned.length != bits) {
    throw FormatException('Panjang biner harus $bits bit (diterima ${cleaned.length} bit).');
  }

  if (!RegExp(r'^[01]+$').hasMatch(cleaned)) {
    throw const FormatException('Input biner cuma boleh 0 dan 1.');
  }

  final int unsignedVal = int.parse(cleaned, radix: 2);
  final int signBit = 1 << (bits - 1);
  if ((unsignedVal & signBit) != 0) {
    return unsignedVal - (1 << bits);
  }
  return unsignedVal;
}

double binaryToFloatingPoint(String rawBinary, int bits) {
  if (bits != 32 && bits != 64) {
    throw const FormatException('Lebar bit floating point harus 32 atau 64.');
  }

  final cleaned = rawBinary.trim().replaceAll('_', '').replaceAll(' ', '');
  if (cleaned.length != bits) {
    throw FormatException('Panjang biner harus $bits bit (diterima ${cleaned.length} bit).');
  }

  if (!RegExp(r'^[01]+$').hasMatch(cleaned)) {
    throw const FormatException('Input biner cuma boleh 0 dan 1.');
  }

  final byteData = ByteData(bits ~/ 8);
  if (bits == 32) {
    byteData.setUint32(0, int.parse(cleaned, radix: 2), Endian.big);
    return byteData.getFloat32(0, Endian.big);
  } else {
    final int high = int.parse(cleaned.substring(0, 32), radix: 2);
    final int low = int.parse(cleaned.substring(32, 64), radix: 2);
    byteData.setUint32(0, high, Endian.big);
    byteData.setUint32(4, low, Endian.big);
    return byteData.getFloat64(0, Endian.big);
  }
}

int _mintaLebarBit(List<int> opsi) {
  stdout.write('Pilih lebar bit (${opsi.join('/')}): ');
  final raw = stdin.readLineSync()?.trim() ?? '';
  final bits = int.tryParse(raw);
  if (bits == null || !opsi.contains(bits)) {
    throw FormatException('Lebar bit tidak valid. Pilih: ${opsi.join(', ')}.');
  }
  return bits;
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
    print('7. Desimal ke Biner (2\'s Complement)');
    print('8. Biner 2\'s Complement ke Desimal');
    print('9. Biner ke Floating Point (IEEE 754 32/64-bit)');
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
    } else if (choice == '7') {
      try {
        final bits = _mintaLebarBit([8, 16, 32]);
        stdout.write('Masukkan bilangan desimal: ');
        final input = stdin.readLineSync()?.trim() ?? '';
        final dec = int.tryParse(input);
        if (dec == null) {
          print('Error: Masukkan bilangan bulat desimal yang bener.');
          continue;
        }
        print('Hasil 2\'s Complement ($bits-bit): ${decimalToTwosComplement(dec, bits)}');
      } on FormatException catch (e) {
        print('Error: ${e.message}');
      }
    } else if (choice == '8') {
      try {
        final bits = _mintaLebarBit([8, 16, 32]);
        stdout.write('Masukin biner 2\'s complement ($bits-bit): ');
        final binInput = stdin.readLineSync() ?? '';
        print('Hasil Desimal: ${twosComplementToDecimal(binInput, bits)}');
      } on FormatException catch (e) {
        print('Error: ${e.message}');
      }
    } else if (choice == '9') {
      try {
        final bits = _mintaLebarBit([32, 64]);
        stdout.write('Masukin biner IEEE 754 ($bits-bit): ');
        final binInput = stdin.readLineSync() ?? '';
        print('Hasil Floating Point: ${binaryToFloatingPoint(binInput, bits)}');
      } on FormatException catch (e) {
        print('Error: ${e.message}');
      }
    } else {
      print('Pilihan menu tidak valid.');
    }
  }
}
