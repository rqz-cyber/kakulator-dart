import 'dart:io';
import 'dart:math';

const daftarDigit = '0123456789ABCDEF';

bool cekBiner(String teks) {
  if (teks.isEmpty) return false;
  for (int i = 0; i < teks.length; i++) {
    if (teks[i] != '0' && teks[i] != '1') return false;
  }
  return true;
}

String desimalKeBasis(int angka, int basis) {
  if (angka == 0) return '0';
  String hasil = '';
  int n = angka.abs();

  while (n > 0) {
    hasil = daftarDigit[n % basis] + hasil;
    n ~/= basis;
  }
  return hasil;
}

int basisKeDesimal(String input, int basis) {
  String teks = input.trim().toUpperCase();
  if (teks.isEmpty) {
    throw FormatException('Input masih kosong.');
  }

  int total = 0;
  for (int i = 0; i < teks.length; i++) {
    int nilai = daftarDigit.indexOf(teks[i]);
    if (nilai < 0 || nilai >= basis) {
      throw FormatException('Karakter "${teks[i]}" tidak valid untuk basis $basis.');
    }
    total = total * basis + nilai;
  }
  return total;
}

void prosesDesimalKeTwosComplement(int angka, int jumlahBit) {
  int batasBawah = -pow(2, jumlahBit - 1).toInt();
  int batasAtas = pow(2, jumlahBit - 1).toInt() - 1;

  if (angka < batasBawah || angka > batasAtas) {
    print('Error: Angka $angka di luar batas $jumlahBit-bit ($batasBawah s/d $batasAtas).');
    return;
  }

  String binerAwal = desimalKeBasis(angka.abs(), 2).padLeft(jumlahBit, '0');

  if (angka >= 0) {
    print('Biner 2\'s Complement ($jumlahBit-bit): $binerAwal');
    return;
  }

  List<int> bit = [];
  for (int i = 0; i < binerAwal.length; i++) {
    bit.add(binerAwal[i] == '0' ? 1 : 0);
  }
  String onesComp = bit.join();

  int sisaTambah = 1;
  for (int i = bit.length - 1; i >= 0; i--) {
    int jumlah = bit[i] + sisaTambah;
    bit[i] = jumlah % 2;
    sisaTambah = jumlah ~/ 2;
  }

  print('Biner Positif ($jumlahBit-bit)       : $binerAwal');
  print('1\'s Complement (dibalik)      : $onesComp');
  print('2\'s Complement (+1)          : ${bit.join()}');
}

void prosesTwosComplementKeDesimal() {
  stdout.write('Masukin biner 2\'s complement (8 / 16 / 32 bit): ');
  String biner = (stdin.readLineSync() ?? '').replaceAll(' ', '').trim();

  if (biner.length != 8 && biner.length != 16 && biner.length != 32) {
    print('Error: Panjang bit harus 8, 16, atau 32 bit (input kamu ${biner.length} bit).');
    return;
  }
  if (!cekBiner(biner)) {
    print('Error: Input biner cuma boleh 0 dan 1.');
    return;
  }

  int hasil = 0;
  if (biner[0] == '1') {
    hasil -= pow(2, biner.length - 1).toInt();
  }
  for (int i = 1; i < biner.length; i++) {
    if (biner[i] == '1') {
      hasil += pow(2, biner.length - 1 - i).toInt();
    }
  }

  print('Hasil Desimal: $hasil');
}

void prosesBinerKeFloat() {
  stdout.write('Masukin biner IEEE 754 (32 atau 64 bit): ');
  String biner = (stdin.readLineSync() ?? '').replaceAll(' ', '').trim();

  if (biner.length != 32 && biner.length != 64) {
    print('Error: Panjang bit harus 32 atau 64 bit (input kamu ${biner.length} bit).');
    return;
  }
  if (!cekBiner(biner)) {
    print('Error: Input biner cuma boleh 0 dan 1.');
    return;
  }

  int panjangExp = biner.length == 32 ? 8 : 11;
  int bias = biner.length == 32 ? 127 : 1023;

  int sign = int.parse(biner[0]);
  String expBit = biner.substring(1, 1 + panjangExp);
  String mantissaBit = biner.substring(1 + panjangExp);

  int expDesimal = basisKeDesimal(expBit, 2);
  int expMaks = pow(2, panjangExp).toInt() - 1;

  double nilaiMantissa = 0.0;
  for (int i = 0; i < mantissaBit.length; i++) {
    if (mantissaBit[i] == '1') {
      nilaiMantissa += pow(2, -(i + 1));
    }
  }

  double tanda = sign == 1 ? -1.0 : 1.0;
  double hasilAkhir;

  if (expDesimal == expMaks) {
    hasilAkhir = nilaiMantissa == 0
        ? (sign == 1 ? double.negativeInfinity : double.infinity)
        : double.nan;
  } else if (expDesimal == 0) {
    hasilAkhir = nilaiMantissa == 0 ? 0.0 : tanda * nilaiMantissa * pow(2, 1 - bias);
  } else {
    hasilAkhir = tanda * (1.0 + nilaiMantissa) * pow(2, expDesimal - bias);
  }

  print('Sign     : $sign (${sign == 1 ? 'Negatif' : 'Positif'})');
  print('Exponent : $expBit (Desimal: $expDesimal, Bias: $bias)');
  print('Mantissa : $mantissaBit (Nilai pecahan: $nilaiMantissa)');
  print('Hasil Floating Point: $hasilAkhir');
}

void main() {
  print('');
  print('Nama  : SHAFA RAMADHANI PUTRA CHEANE');
  print('NPM   : 11125022');
  print('Kelas : 2KA20');

  while (true) {
    print('\n=== KONVERSI BILANGAN ===');
    print('1. Desimal ke Biner, Oktal, Heksadesimal & 2\'s Complement');
    print('2. Biner ke Desimal');
    print('3. Oktal ke Desimal');
    print('4. Heksadesimal ke Desimal');
    print('5. Biner 2\'s Complement ke Desimal');
    print('6. Biner ke Floating Point (IEEE 754)');
    print('0. Keluar');
    stdout.write('Pilih menu: ');
    String pilih = stdin.readLineSync()?.trim() ?? '';

    if (pilih == '0') {
      print('Program selesai.');
      break;
    }

    try {
      switch (pilih) {
        case '1':
          stdout.write('Masukin bilangan bulat desimal: ');
          int? angka = int.tryParse(stdin.readLineSync()?.trim() ?? '');
          if (angka == null) {
            print('Error: Masukin bilangan bulat desimal yang bener.');
            break;
          }

          stdout.write('Pilih lebar bit 2\'s complement (8 / 16 / 32): ');
          int? bit = int.tryParse(stdin.readLineSync()?.trim() ?? '');
          if (bit != 8 && bit != 16 && bit != 32) {
            print('Error: Lebar bit cuma bisa 8, 16, atau 32.');
            break;
          }

          if (angka >= 0) {
            print('Biner (Unsigned) : ${desimalKeBasis(angka, 2)}');
            print('Oktal            : ${desimalKeBasis(angka, 8)}');
            print('Heksadesimal     : ${desimalKeBasis(angka, 16)}');
          } else {
            print('Biner/Oktal/Heksa Unsigned: - (khusus bilangan positif)');
          }
          prosesDesimalKeTwosComplement(angka, bit!);
          break;

        case '2':
          stdout.write('Masukin bilangan biner: ');
          print('Hasil Desimal: ${basisKeDesimal(stdin.readLineSync() ?? '', 2)}');
          break;

        case '3':
          stdout.write('Masukin bilangan oktal: ');
          print('Hasil Desimal: ${basisKeDesimal(stdin.readLineSync() ?? '', 8)}');
          break;

        case '4':
          stdout.write('Masukin bilangan heksadesimal: ');
          print('Hasil Desimal: ${basisKeDesimal(stdin.readLineSync() ?? '', 16)}');
          break;

        case '5':
          prosesTwosComplementKeDesimal();
          break;

        case '6':
          prosesBinerKeFloat();
          break;

        default:
          print('Pilihan menu tidak valid.');
      }
    } on FormatException catch (e) {
      print('Error: ${e.message}');
    }
  }
}
