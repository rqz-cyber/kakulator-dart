import 'dart:io';
import 'dart:math' as math;

class HasilTwosComplement {
  final int nilaiDesimal;
  final int lebarBit;
  final String binerMagnitudo;
  final String onesComplement;
  final String twosComplement;

  const HasilTwosComplement({
    required this.nilaiDesimal,
    required this.lebarBit,
    required this.binerMagnitudo,
    required this.onesComplement,
    required this.twosComplement,
  });
}

class HasilIEEE754 {
  final int lebarBit;
  final int signBit;
  final String exponentBits;
  final String mantissaBits;
  final int exponentRaw;
  final int exponentBias;
  final int exponentUnbiased;
  final double nilaiMantissa;
  final String kategori;
  final double nilaiDesimal;

  const HasilIEEE754({
    required this.lebarBit,
    required this.signBit,
    required this.exponentBits,
    required this.mantissaBits,
    required this.exponentRaw,
    required this.exponentBias,
    required this.exponentUnbiased,
    required this.nilaiMantissa,
    required this.kategori,
    required this.nilaiDesimal,
  });
}

class KakulatotorKonversiBilangan {
  static const String _simbol = '0123456789ABCDEF';

  /// Memformat string biner menjadi kelompok per 4 bit agar mudah dibaca (contoh: 1110 0101).
  static String formatPerNibble(String biner) {
    final bersih = biner.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < bersih.length; i++) {
      if (i > 0 && (bersih.length - i) % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(bersih[i]);
    }
    return buffer.toString();
  }

  /// Konversi bilangan bulat non-negatif ke basis target menggunakan rekursi.
  String keBasisPositif(int nilai, int basis) {
    if (nilai < 0) {
      throw ArgumentError('pake perhitungan Two\'s Complement untuk bilangan negatif');
    }
    if (nilai < basis) return _simbol[nilai];
    return keBasisPositif(nilai ~/ basis, basis) + _simbol[nilai % basis];
  }

  /// Konversi dari basis 2, 8, atau 16 ke desimal.
  int dariBasisKeDesimal(String teks, int basis) {
    final bersih = teks.replaceAll(' ', '').trim().toUpperCase();
    if (bersih.isEmpty) {
      throw const FormatException('Input gaboleh kosong.');
    }

    return bersih.split('').fold<int>(0, (akumulasi, karakter) {
      final indeks = _simbol.indexOf(karakter);
      if (indeks == -1 || indeks >= basis) {
        throw FormatException('Karakter "$karakter" ga valid buat basis $basis.');
      }
      return (akumulasi * basis) + indeks;
    });
  }

  /// Menghitung Two's Complement secara bertahap (magnitudo -> invert -> +1).
  HasilTwosComplement hitungTwosComplement(int nilai, {int lebarBit = 8}) {
    if (![8, 16, 32].contains(lebarBit)) {
      throw const FormatException('Lebar bit harus 8, 16, atau 32.');
    }

    final batasBawah = -math.pow(2, lebarBit - 1).toInt();
    final batasAtas = math.pow(2, lebarBit - 1).toInt() - 1;
    if (nilai < batasBawah || nilai > batasAtas) {
      throw FormatException(
        'Angka $nilai di luar batas $lebarBit-bit (harus: $batasBawah sampai $batasAtas).',
      );
    }

    final magnitudo = keBasisPositif(nilai.abs(), 2).padLeft(lebarBit, '0');
    if (nilai >= 0) {
      return HasilTwosComplement(
        nilaiDesimal: nilai,
        lebarBit: lebarBit,
        binerMagnitudo: magnitudo,
        onesComplement: magnitudo,
        twosComplement: magnitudo,
      );
    }

    final bitList = magnitudo.split('').map((b) => b == '0' ? 1 : 0).toList();
    final ones = bitList.join();

    int carry = 1;
    for (int i = bitList.length - 1; i >= 0; i--) {
      final jumlah = bitList[i] + carry;
      bitList[i] = jumlah % 2;
      carry = jumlah ~/ 2;
    }

    return HasilTwosComplement(
      nilaiDesimal: nilai,
      lebarBit: lebarBit,
      binerMagnitudo: magnitudo,
      onesComplement: ones,
      twosComplement: bitList.join(),
    );
  }

  /// Mengonversi biner Two's Complement ke desimal.
  int bacaTwosComplement(String biner) {
    final bersih = biner.replaceAll(' ', '').trim();
    if (![8, 16, 32].contains(bersih.length)) {
      throw FormatException(
        'Panjang biner harus 8, 16, atau 32 bit (input kamu: ${bersih.length} bit).',
      );
    }
    if (!RegExp(r'^[01]+$').hasMatch(bersih)) {
      throw const FormatException('Biner cuma boleh berisi angka 0 dan 1.');
    }

    final n = bersih.length;
    int total = 0;

    if (bersih[0] == '1') {
      total -= math.pow(2, n - 1).toInt();
    }

    for (int i = 1; i < n; i++) {
      if (bersih[i] == '1') {
        total += math.pow(2, n - 1 - i).toInt();
      }
    }
    return total;
  }

  /// Menguraikan bit IEEE 754 (32-bit atau 64-bit) secara matematis.
  HasilIEEE754 uraikanIEEE754(String biner) {
    final bersih = biner.replaceAll(' ', '').trim();
    if (bersih.length != 32 && bersih.length != 64) {
      throw FormatException(
        'Panjang biner IEEE 754 harus 32 bit atau 64 bit (input kamu: ${bersih.length} bit).',
      );
    }
    if (!RegExp(r'^[01]+$').hasMatch(bersih)) {
      throw const FormatException('Biner cuna boleh berisi angka 0 dan 1.');
    }

    final is32Bit = bersih.length == 32;
    final panjangExp = is32Bit ? 8 : 11;
    final bias = is32Bit ? 127 : 1023;

    final sign = int.parse(bersih[0]);
    final expBits = bersih.substring(1, 1 + panjangExp);
    final mantissaBits = bersih.substring(1 + panjangExp);

    final expRaw = dariBasisKeDesimal(expBits, 2);
    final expMax = (1 << panjangExp) - 1;
    final tanda = sign == 1 ? -1.0 : 1.0;

    double pecahanMantissa = 0.0;
    for (int i = 0; i < mantissaBits.length; i++) {
      if (mantissaBits[i] == '1') {
        pecahanMantissa += math.pow(2, -(i + 1)).toDouble();
      }
    }

    if (expRaw == expMax) {
      final isInf = pecahanMantissa == 0.0;
      return HasilIEEE754(
        lebarBit: bersih.length,
        signBit: sign,
        exponentBits: expBits,
        mantissaBits: mantissaBits,
        exponentRaw: expRaw,
        exponentBias: bias,
        exponentUnbiased: expRaw - bias,
        nilaiMantissa: pecahanMantissa,
        kategori: isInf
            ? (sign == 1 ? 'Negative Infinity (-∞)' : 'Positive Infinity (+∞)')
            : 'NaN (Not a Number)',
        nilaiDesimal: isInf
            ? (sign == 1 ? double.negativeInfinity : double.infinity)
            : double.nan,
      );
    }

    if (expRaw == 0) {
      if (pecahanMantissa == 0.0) {
        return HasilIEEE754(
          lebarBit: bersih.length,
          signBit: sign,
          exponentBits: expBits,
          mantissaBits: mantissaBits,
          exponentRaw: 0,
          exponentBias: bias,
          exponentUnbiased: 1 - bias,
          nilaiMantissa: 0.0,
          kategori: 'Nol ',
          nilaiDesimal: sign == 1 ? -0.0 : 0.0,
        );
      }
      final nilai = tanda * pecahanMantissa * math.pow(2, 1 - bias).toDouble();
      return HasilIEEE754(
        lebarBit: bersih.length,
        signBit: sign,
        exponentBits: expBits,
        mantissaBits: mantissaBits,
        exponentRaw: 0,
        exponentBias: bias,
        exponentUnbiased: 1 - bias,
        nilaiMantissa: pecahanMantissa,
        kategori: 'Subnormal',
        nilaiDesimal: nilai,
      );
    }

    final pangkat = expRaw - bias;
    final nilai = tanda * (1.0 + pecahanMantissa) * math.pow(2, pangkat).toDouble();
    return HasilIEEE754(
      lebarBit: bersih.length,
      signBit: sign,
      exponentBits: expBits,
      mantissaBits: mantissaBits,
      exponentRaw: expRaw,
      exponentBias: bias,
      exponentUnbiased: pangkat,
      nilaiMantissa: pecahanMantissa,
      kategori: 'Normal',
      nilaiDesimal: nilai,
    );
  }
}

class TampilanCLI {
  final KakulatotorKonversiBilangan mesin;

  TampilanCLI(this.mesin);

  void cetakprofil() {
    print('   PROGRAM KONVERSI BILANGAN & REPRESSENTASI BIT (dart)        ');
    print('   Nama  : SHAFA RAMADHANI PUTRA CHEANE                       ');
    print('   NPM   : 11125022  |  Kelas : 2KA20                         ');
  }

  void cetakMenuUtama() {
    print('\nPilih Mode :');
    print('  [A] Desimal -> Biner, Oktal, Heksa & Two\'s Complement');
    print('  [B] Biner / Oktal / Heksa -> Desimal');
    print('  [C] Biner Two\'s Complement -> Desimal (Bilangan Bertanda)');
    print('  [D] Biner IEEE 754 (32/64-bit) -> Floating Point');
    print('  [E] Jalankan Contoh Otomatis ');
    print('  [Z] Keluarr');
    stdout.write('Pilih (A/B/C/D/E/Z): ');
  }

  String _bacaTeks(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync()?.trim() ?? '';
  }

  int _pilihLebarBit(List<int> opsi, {int defaultBit = 8}) {
    final raw = _bacaTeks('Pilih lebar bit (${opsi.join('/')} bit) [Enter = $defaultBit]: ');
    if (raw.isEmpty) return defaultBit;
    final nilai = int.tryParse(raw);
    if (nilai == null || !opsi.contains(nilai)) {
      throw FormatException('Lebar bit GA valid. Pilih ${opsi.join(', ')}.');
    }
    return nilai;
  }

  void jalankanModeA() {
    final input = _bacaTeks('\nMasukkin bilangan bulat desimal (contoh: 25 atau -25): ');
    final nilai = int.tryParse(input);
    if (nilai == null) {
      print('-> Eror: harus masukkin bilangan bulat desimal.');
      return;
    }

    final bit = _pilihLebarBit([8, 16, 32], defaultBit: 8);
    final tc = mesin.hitungTwosComplement(nilai, lebarBit: bit);

    print('\n HASIL KONVERSI DESIMAL ');
    print('Input Desimal           : $nilai');
    if (nilai >= 0) {
      print('Biner (Unsigned)        : ${KakulatotorKonversiBilangan.formatPerNibble(mesin.keBasisPositif(nilai, 2))}');
      print('Oktal                   : ${mesin.keBasisPositif(nilai, 8)}');
      print('Heksadesimal            : ${mesin.keBasisPositif(nilai, 16)}');
    } else {
      print('Basis Unsigned (8/16)   : Tidak berlaku karena nilai negatif');
    }

    print('\n Representasi Biner Bertanda (Two\'s Complement $bit-bit) ');
    if (nilai >= 0) {
      print('Status                  : Bilangan positif (MSB = 0)');
      print('Hasil Biner ($bit-bit)     : ${KakulatotorKonversiBilangan.formatPerNibble(tc.twosComplement)}');
    } else {
      print('1. Biner Positif (|${nilai}|) : ${KakulatotorKonversiBilangan.formatPerNibble(tc.binerMagnitudo)}');
      print('2. 1\'s Complement (Flip): ${KakulatotorKonversiBilangan.formatPerNibble(tc.onesComplement)}');
      print('3. Tambah +1            : + 0000 0001');
      print('   -------------------------------------');
      print('   Hasil 2\'s Complement : ${KakulatotorKonversiBilangan.formatPerNibble(tc.twosComplement)}');
    }
  }

  void jalankanModeB() {
    print('\nPilih basis asal:');
    print('  1. Biner (Basis 2)');
    print('  2. Oktal (Basis 8)');
    print('  3. Heksadesimal (Basis 16)');
    final jenis = _bacaTeks('Pilihan (1/2/3): ');

    final konfigurasi = {
      '1': (basis: 2, nama: 'Biner', contoh: '101101'),
      '2': (basis: 8, nama: 'Oktal', contoh: '55'),
      '3': (basis: 16, nama: 'Heksadesimal', contoh: '2D'),
    }[jenis];

    if (konfigurasi == null) {
      print('-> Eror: Pilihan basis ga valid.');
      return;
    }

    final teks = _bacaTeks('Masukkin bilangan ${konfigurasi.nama} (contohnya: ${konfigurasi.contoh}): ');
    final hasil = mesin.dariBasisKeDesimal(teks, konfigurasi.basis);

    print('\n HASIL KONVERSI KE DESIMAL ');
    print('Input (${konfigurasi.nama})   : ${teks.toUpperCase()}');
    print('Hasil Desimal          : $hasil');
  }

  void jalankanModeC() {
    final biner = _bacaTeks('\nMasukkin biner Two\'s Complement (8, 16, atau 32 bit): ');
    final hasil = mesin.bacaTwosComplement(biner);
    final bersih = biner.replaceAll(' ', '');
    final tanda = bersih[0] == '1' ? 'Negatif (MSB = 1)' : 'Positif (MSB = 0)';

    print('\n HASIL TWO\'S COMPLEMENT KE DESIMAL');
    print('Input Biner (${bersih.length}-bit)    : ${KakulatotorKonversiBilangan.formatPerNibble(bersih)}');
    print('Tanda Bilangan         : $tanda');
    print('Hasil Desimal          : $hasil');
  }

  void jalankanModeD() {
    print('\nFormat Biner IEEE 754:');
    print('  - 32-bit (Single Precision) : 1 bit Sign + 8 bit Exponent + 23 bit Mantissa');
    print('  - 64-bit (Double Precision) : 1 bit Sign + 11 bit Exponent + 52 bit Mantissa');
    final biner = _bacaTeks('Masukkin deretan bit IEEE 754: ');
    final fp = mesin.uraikanIEEE754(biner);
    _cetakHasilIEEE754(fp);
  }

  void _cetakHasilIEEE754(HasilIEEE754 fp) {
    final tandaStr = fp.signBit == 1 ? 'Negatif (-)' : 'Positif (+)';
    print('\n HASIL BINER KE FLOATING POINT ');
    print('Presisi                : ${fp.lebarBit}-bit IEEE 754 (${fp.kategori})');
    print('Pemecahan Bit          : [${fp.signBit}] [${fp.exponentBits}] [${KakulatotorKonversiBilangan.formatPerNibble(fp.mantissaBits)}]');
    print('  * Sign (S)           : ${fp.signBit} -> $tandaStr');
    print('  * Exponent (E)       : ${fp.exponentBits} (Desimal: ${fp.exponentRaw}, Bias: ${fp.exponentBias})');
    print('  * Pangkat Sebenarnya : ${fp.exponentRaw} - ${fp.exponentBias} = ${fp.exponentUnbiased}');
    print('  * Pecahan Mantissa   : ${fp.nilaiMantissa}');
    if (fp.kategori == 'Normal (Normalized)') {
      print('Rumus Hitung           : (-1)^${fp.signBit} x (1 + ${fp.nilaiMantissa}) x 2^(${fp.exponentUnbiased})');
    }
    print('Hasil Floating Point   : ${fp.nilaiDesimal}');
  }

  void jalankanDemoOtomatis() {
    print('\n DEMO OTOMATIS SEMUA FITUR ]');

    // Contoh 1: Bilangan negatif -18 dalam 8-bit Two's Complement
    final contohTc = mesin.hitungTwosComplement(-18, lebarBit: 8);
    print('\n[Contoh 1] Desimal -18 ke Biner Two\'s Complement (8-bit):');
    print('  Magnitudo (+18) : ${KakulatotorKonversiBilangan.formatPerNibble(contohTc.binerMagnitudo)}');
    print('  1\'s Complement  : ${KakulatotorKonversiBilangan.formatPerNibble(contohTc.onesComplement)}');
    print('  2\'s Complement  : ${KakulatotorKonversiBilangan.formatPerNibble(contohTc.twosComplement)}');

    // Contoh 2: Biner Two's Complement ke Desimal
    const binerNegatif = '11101110';
    print('\n[Contoh 2] Biner 2\'s Complement $binerNegatif ke Desimal:');
    print('  Hasil Desimal   : ${mesin.bacaTwosComplement(binerNegatif)}');

    // Contoh 3: Biner IEEE 754 32-bit ke Floating Point (nilai -12.375)
    // Sign=1, Exp=10000010 (130 - 127 = 3), Mantissa=10001100000000000000000 (0.546875)
    // -1 * 1.546875 * 2^3 = -12.375
    const binerFloat = '11000001010001100000000000000000';
    print('\n[Contoh 3] Biner IEEE 754 32-bit ke Floatin Point:');
    _cetakHasilIEEE754(mesin.uraikanIEEE754(binerFloat));
  }
}

void main() {
  final mesin = KakulatotorKonversiBilangan();
  final ui = TampilanCLI(mesin);

  ui.cetakprofil();

  while (true) {
    ui.cetakMenuUtama();
    final pilihan = (stdin.readLineSync()?.trim() ?? '').toUpperCase();

    try {
      switch (pilihan) {
        case 'A':
          ui.jalankanModeA();
          break;
        case 'B':
          ui.jalankanModeB();
          break;
        case 'C':
          ui.jalankanModeC();
          break;
        case 'D':
          ui.jalankanModeD();
          break;
        case 'E':
          ui.jalankanDemoOtomatis();
          break;
        case 'Z':
          print('Program selesai. makasih sampai jumpa.');
          return;
        default:
          print('-> Pilihan "$pilihan" tidak tersedia. Silakan ketik A, B, C, D, E, atau Z.');
      }
    } on FormatException catch (e) {
      print('-> Eror Input: ${e.message}');
    } catch (e) {
      print('-> salah: $e');
    }
  }
}
