import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'package:convert/convert.dart';

class CryptoData {
  static Map<String, Uint8List> encryptWithMnemonic(Uint8List data, String mnemonic) {
    // Derive key from mnemonic using SHA-256
    final keyBytes = sha256.convert(hasher(mnemonic)).bytes; // Use a simple hash for now
    final key = Key(Uint8List.fromList(keyBytes));
    
    final iv = IV.fromLength(12); // GCM standard IV length
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    
    final encrypted = encrypter.encryptBytes(data, iv: iv);
    
    // In encrypt package, for GCM, the tag is usually appended or handled. 
    // However, looking at the source of 'encrypt' package (PointyCastle adapter),
    // it typically returns ciphertext + mac.
    // Standard MAC length is 16 bytes (128 bits).
    
    final combined = encrypted.bytes;
    final macLength = 16;
    final cipherText = combined.sublist(0, combined.length - macLength);
    final authTag = combined.sublist(combined.length - macLength);
    
    return {
      'cipherText': Uint8List.fromList(cipherText),
      'authTag': Uint8List.fromList(authTag),
      'nonce': iv.bytes,
    };
  }

  static Uint8List decryptWithMnemonic(
    Uint8List cipherText,
    Uint8List authTag,
    Uint8List nonce,
    String mnemonic,
  ) {
    final keyBytes = sha256.convert(hasher(mnemonic)).bytes;
    final key = Key(Uint8List.fromList(keyBytes));
    final iv = IV(nonce);
    
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    
    // Reconstruct the combined bytes expected by the encrypt package
    final combined = Uint8List(cipherText.length + authTag.length);
    combined.setAll(0, cipherText);
    combined.setAll(cipherText.length, authTag);
    
    final encrypted = Encrypted(combined);
    
    return Uint8List.fromList(encrypter.decryptBytes(encrypted, iv: iv));
  }
  
  static List<int> hasher(String value) {
     return SystemEncoding().encode(value);
  }
}

// Simple encoding helper
class SystemEncoding {
  List<int> encode(String value) => value.codeUnits;
}
