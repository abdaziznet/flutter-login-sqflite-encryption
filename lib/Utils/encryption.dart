import 'package:encrypt/encrypt.dart' as encrypt;

class Encryption {
  static final key = encrypt.Key.fromSecureRandom(32);
  static final iv = encrypt.IV.fromSecureRandom(16);
  static final encrypter = encrypt.Encrypter(encrypt.AES(key));

  //For AES Encryption/Decryption
  static encrypt.Encrypted encryptAES(String text) {
    final encrypted = encrypter.encrypt(text, iv: iv);
    return encrypted;
  }

  static String decryptAES(encrypt.Encrypted text) {
    final decrypted = encrypter.decrypt(text, iv: iv);
    return decrypted;
  }

  //For Fernet Encryption/Decryption
  static final keyFernet =
      encrypt.Key.fromUtf8('abdulazizmutamimahnadarasyadams!');
  // if you need to use the ttl feature, you'll need to use APIs in the algorithm itself
  static final fernet = encrypt.Fernet(keyFernet);
  static final encrypterFernet = encrypt.Encrypter(fernet);

  static encrypt.Encrypted encryptFernet(String text) {
    final encrypted = encrypterFernet.encrypt(text);
    return encrypted;
  }

  static String decryptFernet(encrypt.Encrypted text) {
    return encrypterFernet.decrypt(text);
  }

  // For Salsa20 Encryption/Decryption
  static final keySalsa20 = encrypt.Key.fromLength(32);
  static final ivSalsa20 = encrypt.IV.fromLength(8);
  static final encrypteSalsa20 = encrypt.Encrypter(encrypt.Salsa20(keySalsa20));

  static encrypt.Encrypted encryptSalsa20(String text) {
    final encrypted = encrypteSalsa20.encrypt(text, iv: ivSalsa20);
    return encrypted;
  }

  static String decryptSalsa20(encrypt.Encrypted text) {
    return encrypteSalsa20.decrypt(text, iv: ivSalsa20);
  }
}
